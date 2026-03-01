cmake_minimum_required(VERSION 3.16)
project(sfsdb_native)

set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 包含 OpenHarmony NAPI 头文件
include_directories(${OHOS_SDK_PATH}/native/sdk/include/napi)

# 编译 Go 代码为静态库
add_custom_command(
  OUTPUT libsfsdb.a
  COMMAND go build -buildmode=c-archive -o libsfsdb.a ${CMAKE_SOURCE_DIR}/sfsdb_service.go
  DEPENDS ${CMAKE_SOURCE_DIR}/sfsdb_service.go
  WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
)

# 创建共享库
add_library(sfsdb SHARED
  sfsdb_napi.cpp
  libsfsdb.a
)

# 链接依赖
target_link_libraries(sfsdb
  libace_napi.z.so
  libhilog_ndk.z.so
)

# 设置输出目录
set_target_properties(sfsdb PROPERTIES
  LIBRARY_OUTPUT_DIRECTORY ${CMAKE_SOURCE_DIR}/../libs/${OHOS_ARCH}
)
