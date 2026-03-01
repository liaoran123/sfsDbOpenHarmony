package main

// #include <stdlib.h>
import "C"

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"unsafe"

	"github.com/liaoran123/sfsDb/engine"
	"github.com/liaoran123/sfsDb/storage"
)

var dbManager *storage.DBManager
var tables = make(map[int]*engine.Table)
var nextTableId = 1

// 确保目录存在
func ensureDir(dir string) error {
	return os.MkdirAll(dir, 0755)
}

//export InitDatabase
func InitDatabase(dbPath *byte) int {
	goPath := CGoString(dbPath)
	fmt.Printf("Initializing database at: %s\n", goPath)

	// 确保目录存在
	if err := ensureDir(filepath.Dir(goPath)); err != nil {
		fmt.Printf("Failed to create directory: %v\n", err)
		return 3 // FILE_ERROR
	}

	dbManager = storage.GetDBManager()
	_, err := dbManager.OpenDB(goPath)
	if err != nil {
		fmt.Printf("Failed to open database: %v\n", err)
		return 1 // ERROR
	}

	fmt.Println("Database initialized successfully")
	return 0 // OK
}

//export CreateTable
func CreateTable(tableName *byte) int {
	name := CGoString(tableName)
	fmt.Printf("Creating table: %s\n", name)

	table, err := engine.TableNew(name)
	if err != nil {
		fmt.Printf("Failed to create table: %v\n", err)
		return -1 // ERROR
	}

	tableId := nextTableId
	tables[tableId] = table
	nextTableId++

	fmt.Printf("Table created successfully with ID: %d\n", tableId)
	return tableId
}

//export SetTableFields
func SetTableFields(tableHandle int, fieldsJson *byte) int {
	table, ok := tables[tableHandle]
	if !ok {
		fmt.Printf("Table not found: %d\n", tableHandle)
		return 2 // INVALID_PARAM
	}

	fieldsStr := CGoString(fieldsJson)
	fmt.Printf("Setting fields: %s\n", fieldsStr)

	var fields map[string]interface{}
	if err := json.Unmarshal([]byte(fieldsStr), &fields); err != nil {
		fmt.Printf("Failed to parse fields JSON: %v\n", err)
		return 2 // INVALID_PARAM
	}

	if err := table.SetFields(fields); err != nil {
		fmt.Printf("Failed to set fields: %v\n", err)
		return 1 // ERROR
	}

	fmt.Println("Fields set successfully")
	return 0 // OK
}

//export CreateIndex
func CreateIndex(tableHandle int, indexType *byte, indexName *byte, fieldsJson *byte) int {
	table, ok := tables[tableHandle]
	if !ok {
		fmt.Printf("Table not found: %d\n", tableHandle)
		return 2 // INVALID_PARAM
	}

	typeStr := CGoString(indexType)
	nameStr := CGoString(indexName)
	fieldsStr := CGoString(fieldsJson)
	fmt.Printf("Creating index: type=%s, name=%s, fields=%s\n", typeStr, nameStr, fieldsStr)

	var fields []string
	if err := json.Unmarshal([]byte(fieldsStr), &fields); err != nil {
		fmt.Printf("Failed to parse fields JSON: %v\n", err)
		return 2 // INVALID_PARAM
	}

	var index engine.Index
	var err error

	switch typeStr {
	case "primary":
		index, err = engine.DefaultPrimaryKeyNew(nameStr)
	case "normal":
		index, err = engine.DefaultNormalIndexNew(nameStr)
	default:
		fmt.Printf("Invalid index type: %s\n", typeStr)
		return 2 // INVALID_PARAM
	}

	if err != nil {
		fmt.Printf("Failed to create index: %v\n", err)
		return 1 // ERROR
	}

	for _, field := range fields {
		index.AddFields(field)
	}

	if err := table.CreateIndex(index); err != nil {
		fmt.Printf("Failed to create index: %v\n", err)
		return 5 // INDEX_ERROR
	}

	fmt.Printf("Index created successfully: %s\n", nameStr)
	return 0 // OK
}

//export InsertData
func InsertData(tableHandle int, dataJson *byte) int64 {
	table, ok := tables[tableHandle]
	if !ok {
		fmt.Printf("Table not found: %d\n", tableHandle)
		return -1 // ERROR
	}

	dataStr := CGoString(dataJson)
	fmt.Printf("Inserting data: %s\n", dataStr)

	var data map[string]interface{}
	if err := json.Unmarshal([]byte(dataStr), &data); err != nil {
		fmt.Printf("Failed to parse data JSON: %v\n", err)
		return -1 // ERROR
	}

	id, err := table.Insert(&data)
	if err != nil {
		fmt.Printf("Failed to insert data: %v\n", err)
		return -1 // ERROR
	}

	fmt.Printf("Data inserted successfully with ID: %d\n", id)
	return int64(id)
}

//export SearchData
func SearchData(tableHandle int, queryJson *byte) *byte {
	table, ok := tables[tableHandle]
	if !ok {
		fmt.Printf("Table not found: %d\n", tableHandle)
		return CString("[]")
	}

	queryStr := CGoString(queryJson)
	fmt.Printf("Searching with query: %s\n", queryStr)

	var query map[string]interface{}
	if err := json.Unmarshal([]byte(queryStr), &query); err != nil {
		fmt.Printf("Failed to parse query JSON: %v\n", err)
		return CString("[]")
	}

	iter, err := table.Search(&query)
	if err != nil {
		fmt.Printf("Failed to search data: %v\n", err)
		return CString("[]")
	}
	defer iter.Release()

	records := iter.GetRecordSet(true)
	defer records.Release()

	jsonData, err := json.Marshal(records)
	if err != nil {
		fmt.Printf("Failed to marshal records: %v\n", err)
		return CString("[]")
	}

	fmt.Printf("Search completed successfully, found %d records\n", len(records))
	return CString(string(jsonData))
}

//export UpdateData
func UpdateData(tableHandle int, dataJson *byte) int {
	table, ok := tables[tableHandle]
	if !ok {
		fmt.Printf("Table not found: %d\n", tableHandle)
		return 2 // INVALID_PARAM
	}

	dataStr := CGoString(dataJson)
	fmt.Printf("Updating data: %s\n", dataStr)

	var data map[string]interface{}
	if err := json.Unmarshal([]byte(dataStr), &data); err != nil {
		fmt.Printf("Failed to parse data JSON: %v\n", err)
		return 2 // INVALID_PARAM
	}

	if err := table.Update(&data); err != nil {
		fmt.Printf("Failed to update data: %v\n", err)
		return 1 // ERROR
	}

	fmt.Println("Data updated successfully")
	return 0 // OK
}

//export DeleteData
func DeleteData(tableHandle int, conditionJson *byte) int {
	table, ok := tables[tableHandle]
	if !ok {
		fmt.Printf("Table not found: %d\n", tableHandle)
		return 2 // INVALID_PARAM
	}

	conditionStr := CGoString(conditionJson)
	fmt.Printf("Deleting with condition: %s\n", conditionStr)

	var condition map[string]interface{}
	if err := json.Unmarshal([]byte(conditionStr), &condition); err != nil {
		fmt.Printf("Failed to parse condition JSON: %v\n", err)
		return 2 // INVALID_PARAM
	}

	if err := table.Delete(&condition); err != nil {
		fmt.Printf("Failed to delete data: %v\n", err)
		return 1 // ERROR
	}

	fmt.Println("Data deleted successfully")
	return 0 // OK
}

//export CloseDatabase
func CloseDatabase() int {
	if dbManager != nil {
		dbManager.CloseDB()
		fmt.Println("Database closed successfully")
	}
	return 0 // OK
}

//export FreeMemory
func FreeMemory(ptr *byte) {
	if ptr != nil {
		CFree(ptr)
		fmt.Println("Memory freed")
	}
}

// CGoString converts a C string to a Go string
func CGoString(cstr *byte) string {
	if cstr == nil {
		return ""
	}
	return string(CBytes(cstr))
}

// CString converts a Go string to a C string
func CString(str string) *byte {
	cstr := C.CString(str)
	return (*byte)(unsafe.Pointer(cstr))
}

// CBytes converts a C string to a Go byte slice
func CBytes(cstr *byte) []byte {
	if cstr == nil {
		return nil
	}
	var bytes []byte
	for i := 0; ; i++ {
		b := *(*byte)(unsafe.Pointer(uintptr(unsafe.Pointer(cstr)) + uintptr(i)))
		if b == 0 {
			break
		}
		bytes = append(bytes, b)
	}
	return bytes
}

// CFree frees memory allocated by CString
func CFree(ptr *byte) {
	if ptr != nil {
		// 在 CGO 中，需要使用 C.free 来释放内存
		// 确保导入了 "C" 包
		C.free(unsafe.Pointer(ptr))
	}
}

func main() {
	// Dummy main function required by Go
	fmt.Println("sfsDb OpenHarmony Service")
}
