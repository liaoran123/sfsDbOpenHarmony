#include "napi/native_api.h"
#include "napi/native_node_api.h"
#include <string>
#include <map>
#include <vector>

// 导入 Go 函数
extern "C" {
    int InitDatabase(const char* dbPath);
    int CreateTable(const char* tableName);
    int SetTableFields(int tableHandle, const char* fieldsJson);
    int CreateIndex(int tableHandle, const char* indexType, const char* indexName, const char* fieldsJson);
    int64_t InsertData(int tableHandle, const char* dataJson);
    char* SearchData(int tableHandle, const char* queryJson);
    int UpdateData(int tableHandle, const char* dataJson);
    int DeleteData(int tableHandle, const char* conditionJson);
    int CloseDatabase();
    void FreeMemory(char* ptr);
}

// NAPI 回调函数
static napi_value NapiInitDatabase(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    
    char dbPath[1024];
    size_t dbPathLength;
    napi_get_value_string_utf8(env, args[0], dbPath, sizeof(dbPath), &dbPathLength);
    
    int result = InitDatabase(dbPath);
    napi_value returnValue;
    napi_create_int32(env, result, &returnValue);
    return returnValue;
}

static napi_value NapiCreateTable(napi_env env, napi_callback_info info) {
    size_t argc = 1;
    napi_value args[1];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    
    char tableName[256];
    size_t tableNameLength;
    napi_get_value_string_utf8(env, args[0], tableName, sizeof(tableName), &tableNameLength);
    
    int result = CreateTable(tableName);
    napi_value returnValue;
    napi_create_int32(env, result, &returnValue);
    return returnValue;
}

static napi_value NapiSetTableFields(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    
    int tableHandle;
    napi_get_value_int32(env, args[0], &tableHandle);
    
    char fieldsJson[1024];
    size_t fieldsJsonLength;
    napi_get_value_string_utf8(env, args[1], fieldsJson, sizeof(fieldsJson), &fieldsJsonLength);
    
    int result = SetTableFields(tableHandle, fieldsJson);
    napi_value returnValue;
    napi_create_int32(env, result, &returnValue);
    return returnValue;
}

static napi_value NapiCreateIndex(napi_env env, napi_callback_info info) {
    size_t argc = 4;
    napi_value args[4];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    
    int tableHandle;
    napi_get_value_int32(env, args[0], &tableHandle);
    
    char indexType[32];
    size_t indexTypeLength;
    napi_get_value_string_utf8(env, args[1], indexType, sizeof(indexType), &indexTypeLength);
    
    char indexName[256];
    size_t indexNameLength;
    napi_get_value_string_utf8(env, args[2], indexName, sizeof(indexName), &indexNameLength);
    
    char fieldsJson[512];
    size_t fieldsJsonLength;
    napi_get_value_string_utf8(env, args[3], fieldsJson, sizeof(fieldsJson), &fieldsJsonLength);
    
    int result = CreateIndex(tableHandle, indexType, indexName, fieldsJson);
    napi_value returnValue;
    napi_create_int32(env, result, &returnValue);
    return returnValue;
}

static napi_value NapiInsertData(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    
    int tableHandle;
    napi_get_value_int32(env, args[0], &tableHandle);
    
    char dataJson[1024];
    size_t dataJsonLength;
    napi_get_value_string_utf8(env, args[1], dataJson, sizeof(dataJson), &dataJsonLength);
    
    int64_t result = InsertData(tableHandle, dataJson);
    napi_value returnValue;
    napi_create_int64(env, result, &returnValue);
    return returnValue;
}

static napi_value NapiSearchData(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    
    int tableHandle;
    napi_get_value_int32(env, args[0], &tableHandle);
    
    char queryJson[1024];
    size_t queryJsonLength;
    napi_get_value_string_utf8(env, args[1], queryJson, sizeof(queryJson), &queryJsonLength);
    
    char* result = SearchData(tableHandle, queryJson);
    napi_value returnValue;
    napi_create_string_utf8(env, result, NAPI_AUTO_LENGTH, &returnValue);
    FreeMemory(result);
    return returnValue;
}

static napi_value NapiUpdateData(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    
    int tableHandle;
    napi_get_value_int32(env, args[0], &tableHandle);
    
    char dataJson[1024];
    size_t dataJsonLength;
    napi_get_value_string_utf8(env, args[1], dataJson, sizeof(dataJson), &dataJsonLength);
    
    int result = UpdateData(tableHandle, dataJson);
    napi_value returnValue;
    napi_create_int32(env, result, &returnValue);
    return returnValue;
}

static napi_value NapiDeleteData(napi_env env, napi_callback_info info) {
    size_t argc = 2;
    napi_value args[2];
    napi_get_cb_info(env, info, &argc, args, nullptr, nullptr);
    
    int tableHandle;
    napi_get_value_int32(env, args[0], &tableHandle);
    
    char conditionJson[1024];
    size_t conditionJsonLength;
    napi_get_value_string_utf8(env, args[1], conditionJson, sizeof(conditionJson), &conditionJsonLength);
    
    int result = DeleteData(tableHandle, conditionJson);
    napi_value returnValue;
    napi_create_int32(env, result, &returnValue);
    return returnValue;
}

static napi_value NapiCloseDatabase(napi_env env, napi_callback_info info) {
    int result = CloseDatabase();
    napi_value returnValue;
    napi_create_int32(env, result, &returnValue);
    return returnValue;
}

// 注册 NAPI 模块
static napi_value RegisterModule(napi_env env, napi_value exports) {
    napi_property_descriptor desc[] = {
        {"initDatabase", nullptr, NapiInitDatabase, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"createTable", nullptr, NapiCreateTable, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"setTableFields", nullptr, NapiSetTableFields, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"createIndex", nullptr, NapiCreateIndex, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"insertData", nullptr, NapiInsertData, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"searchData", nullptr, NapiSearchData, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"updateData", nullptr, NapiUpdateData, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"deleteData", nullptr, NapiDeleteData, nullptr, nullptr, nullptr, napi_default, nullptr},
        {"closeDatabase", nullptr, NapiCloseDatabase, nullptr, nullptr, nullptr, napi_default, nullptr}
    };
    napi_define_properties(env, exports, sizeof(desc) / sizeof(desc[0]), desc);
    return exports;
}

NAPI_MODULE(sfsdb, RegisterModule)
