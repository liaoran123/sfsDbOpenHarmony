import { SfsDb, SfsDbError } from '../utils/SfsDb';
import hilog from '@ohos.hilog';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct Index {
  @State message: string = 'sfsDb OpenHarmony Example';
  @State result: string = '';
  private sfsDb: SfsDb = new SfsDb();

  async aboutToAppear() {
    await this.testSfsDb();
  }

  async testSfsDb() {
    try {
      // 获取应用存储路径
      const context = getContext(this) as common.UIAbilityContext;
      const filesDir = context.filesDir;
      const dbPath = `${filesDir}/test.db`;

      this.message = `Initializing database at: ${dbPath}`;
      hilog.info(0x0000, 'SfsDbExample', 'Database path: %{public}s', dbPath);

      // 初始化数据库
      const initResult = await this.sfsDb.initDatabase(dbPath);
      if (initResult !== SfsDbError.OK) {
        this.result = `Failed to initialize database: ${initResult}`;
        return;
      }

      // 创建表
      await this.sfsDb.createTable('users');

      // 设置字段
      const setFieldsResult = await this.sfsDb.setTableFields('users', {
        id: 0,
        name: '',
        age: 0,
        email: ''
      });
      if (setFieldsResult !== SfsDbError.OK) {
        this.result = `Failed to set fields: ${setFieldsResult}`;
        return;
      }

      // 创建主键索引
      const createIndexResult = await this.sfsDb.createIndex('users', 'primary', 'id_index', ['id']);
      if (createIndexResult !== SfsDbError.OK) {
        this.result = `Failed to create index: ${createIndexResult}`;
        return;
      }

      // 插入数据
      const id = await this.sfsDb.insertData('users', {
        id: 1,
        name: 'John Doe',
        age: 30,
        email: 'john@example.com'
      });
      this.result += `Inserted data with ID: ${id}\n`;

      // 查询数据
      const records = await this.sfsDb.searchData('users', { id: 1 });
      this.result += `Search result: ${JSON.stringify(records)}\n`;

      // 更新数据
      const updateResult = await this.sfsDb.updateData('users', {
        id: 1,
        name: 'John Smith',
        email: 'john.smith@example.com'
      });
      if (updateResult !== SfsDbError.OK) {
        this.result += `Failed to update data: ${updateResult}\n`;
        return;
      }

      // 再次查询数据
      const updatedRecords = await this.sfsDb.searchData('users', { id: 1 });
      this.result += `Updated result: ${JSON.stringify(updatedRecords)}\n`;

      // 删除数据
      const deleteResult = await this.sfsDb.deleteData('users', { id: 1 });
      if (deleteResult !== SfsDbError.OK) {
        this.result += `Failed to delete data: ${deleteResult}\n`;
        return;
      }

      // 验证删除
      const deletedRecords = await this.sfsDb.searchData('users', { id: 1 });
      this.result += `Deleted result: ${JSON.stringify(deletedRecords)}\n`;

      // 关闭数据库
      const closeResult = await this.sfsDb.closeDatabase();
      if (closeResult !== SfsDbError.OK) {
        this.result += `Failed to close database: ${closeResult}\n`;
        return;
      }

      this.result += 'All operations completed successfully!';
    } catch (error) {
      this.result = `Error: ${error}`;
      hilog.error(0x0000, 'SfsDbExample', 'Error: %{public}s', error);
    }
  }

  build() {
    Row() {
      Column() {
        Text(this.message)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 20 })

        Text(this.result)
          .fontSize(14)
          .textAlign(TextAlign.Start)
          .margin({ top: 10 })
          .width('100%')
          .height('80%')
          .scrollable(true)
      }
      .width('100%')
      .height('100%')
      .padding(20)
    }
    .height('100%')
  }
}
