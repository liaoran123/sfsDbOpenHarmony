import hilog from '@ohos.hilog';
import nativeSfsDb from 'libsfsdb.so';

export enum SfsDbError {
  OK = 0,
  ERROR = 1,
  INVALID_PARAM = 2,
  FILE_ERROR = 3,
  MEMORY_ERROR = 4,
  INDEX_ERROR = 5,
  TRANSACTION_ERROR = 6
}

export class SfsDb {
  private tableHandles: Map<string, number> = new Map();
  
  /**
   * 初始化数据库
   * @param dbPath 数据库路径
   * @returns 错误码
   */
  async initDatabase(dbPath: string): Promise<number> {
    hilog.info(0x0000, 'SfsDb', 'Initializing database at: %{public}s', dbPath);
    const result = nativeSfsDb.initDatabase(dbPath);
    hilog.info(0x0000, 'SfsDb', 'Database initialization result: %{public}d', result);
    return result;
  }
  
  /**
   * 创建表
   * @param tableName 表名
   * @returns 表句柄
   */
  async createTable(tableName: string): Promise<number> {
    hilog.info(0x0000, 'SfsDb', 'Creating table: %{public}s', tableName);
    const handle = nativeSfsDb.createTable(tableName);
    if (handle < 0) {
      hilog.error(0x0000, 'SfsDb', 'Failed to create table: %{public}d', handle);
      throw new Error(`Failed to create table: ${handle}`);
    }
    this.tableHandles.set(tableName, handle);
    hilog.info(0x0000, 'SfsDb', 'Table created successfully with handle: %{public}d', handle);
    return handle;
  }
  
  /**
   * 设置表字段
   * @param tableName 表名
   * @param fields 字段定义
   * @returns 错误码
   */
  async setTableFields(tableName: string, fields: Record<string, any>): Promise<number> {
    const handle = this.tableHandles.get(tableName);
    if (!handle) {
      hilog.error(0x0000, 'SfsDb', 'Table not found: %{public}s', tableName);
      return SfsDbError.INVALID_PARAM;
    }
    const fieldsJson = JSON.stringify(fields);
    hilog.debug(0x0000, 'SfsDb', 'Setting fields: %{public}s', fieldsJson);
    const result = nativeSfsDb.setTableFields(handle, fieldsJson);
    hilog.info(0x0000, 'SfsDb', 'Set fields result: %{public}d', result);
    return result;
  }
  
  /**
   * 创建索引
   * @param tableName 表名
   * @param indexType 索引类型
   * @param indexName 索引名称
   * @param fields 索引字段
   * @returns 错误码
   */
  async createIndex(tableName: string, indexType: string, indexName: string, fields: string[]): Promise<number> {
    const handle = this.tableHandles.get(tableName);
    if (!handle) {
      hilog.error(0x0000, 'SfsDb', 'Table not found: %{public}s', tableName);
      return SfsDbError.INVALID_PARAM;
    }
    const fieldsJson = JSON.stringify(fields);
    hilog.debug(0x0000, 'SfsDb', 'Creating index: type=%{public}s, name=%{public}s, fields=%{public}s', indexType, indexName, fieldsJson);
    const result = nativeSfsDb.createIndex(handle, indexType, indexName, fieldsJson);
    hilog.info(0x0000, 'SfsDb', 'Create index result: %{public}d', result);
    return result;
  }
  
  /**
   * 插入数据
   * @param tableName 表名
   * @param data 数据
   * @returns 插入的ID
   */
  async insertData(tableName: string, data: Record<string, any>): Promise<number> {
    const handle = this.tableHandles.get(tableName);
    if (!handle) {
      hilog.error(0x0000, 'SfsDb', 'Table not found: %{public}s', tableName);
      throw new Error('Table not found');
    }
    const dataJson = JSON.stringify(data);
    hilog.debug(0x0000, 'SfsDb', 'Inserting data: %{public}s', dataJson);
    const id = nativeSfsDb.insertData(handle, dataJson);
    if (id < 0) {
      hilog.error(0x0000, 'SfsDb', 'Failed to insert data: %{public}d', id);
      throw new Error(`Failed to insert data: ${id}`);
    }
    hilog.info(0x0000, 'SfsDb', 'Data inserted successfully with ID: %{public}d', id);
    return id;
  }
  
  /**
   * 查询数据
   * @param tableName 表名
   * @param query 查询条件
   * @returns 查询结果
   */
  async searchData(tableName: string, query: Record<string, any>): Promise<Record<string, any>[]> {
    const handle = this.tableHandles.get(tableName);
    if (!handle) {
      hilog.error(0x0000, 'SfsDb', 'Table not found: %{public}s', tableName);
      throw new Error('Table not found');
    }
    const queryJson = JSON.stringify(query);
    hilog.debug(0x0000, 'SfsDb', 'Searching with query: %{public}s', queryJson);
    const resultJson = nativeSfsDb.searchData(handle, queryJson);
    try {
      const result = JSON.parse(resultJson);
      hilog.info(0x0000, 'SfsDb', 'Search completed successfully, found %{public}d records', result.length);
      return result;
    } catch (error) {
      hilog.error(0x0000, 'SfsDb', 'Failed to parse search result: %{public}s', error);
      return [];
    }
  }
  
  /**
   * 更新数据
   * @param tableName 表名
   * @param data 更新数据
   * @returns 错误码
   */
  async updateData(tableName: string, data: Record<string, any>): Promise<number> {
    const handle = this.tableHandles.get(tableName);
    if (!handle) {
      hilog.error(0x0000, 'SfsDb', 'Table not found: %{public}s', tableName);
      return SfsDbError.INVALID_PARAM;
    }
    const dataJson = JSON.stringify(data);
    hilog.debug(0x0000, 'SfsDb', 'Updating data: %{public}s', dataJson);
    const result = nativeSfsDb.updateData(handle, dataJson);
    hilog.info(0x0000, 'SfsDb', 'Update data result: %{public}d', result);
    return result;
  }
  
  /**
   * 删除数据
   * @param tableName 表名
   * @param condition 删除条件
   * @returns 错误码
   */
  async deleteData(tableName: string, condition: Record<string, any>): Promise<number> {
    const handle = this.tableHandles.get(tableName);
    if (!handle) {
      hilog.error(0x0000, 'SfsDb', 'Table not found: %{public}s', tableName);
      return SfsDbError.INVALID_PARAM;
    }
    const conditionJson = JSON.stringify(condition);
    hilog.debug(0x0000, 'SfsDb', 'Deleting with condition: %{public}s', conditionJson);
    const result = nativeSfsDb.deleteData(handle, conditionJson);
    hilog.info(0x0000, 'SfsDb', 'Delete data result: %{public}d', result);
    return result;
  }
  
  /**
   * 关闭数据库
   * @returns 错误码
   */
  async closeDatabase(): Promise<number> {
    hilog.info(0x0000, 'SfsDb', 'Closing database');
    const result = nativeSfsDb.closeDatabase();
    hilog.info(0x0000, 'SfsDb', 'Close database result: %{public}d', result);
    return result;
  }
}
