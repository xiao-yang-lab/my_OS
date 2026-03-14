/* 基本类型定义 - Freestanding Environment */

#ifndef _TYPES_H_
#define _TYPES_H_

/* 无符号整数类型 */
typedef unsigned char      uint8_t;
typedef unsigned short     uint16_t;
typedef unsigned int       uint32_t;
typedef unsigned long long uint64_t;

/* 有符号整数类型 */
typedef signed char        int8_t;
typedef short              int16_t;
typedef int                int32_t;
typedef long long          int64_t;

/* 指针类型 */
typedef uint32_t           uintptr_t;
typedef int32_t            intptr_t;

/* 布尔值 */
typedef unsigned char      bool;
#define true               1
#define false              0

/* NULL 指针 */
#ifndef NULL
#define NULL               ((void *)0)
#endif

/* 大小类型 */
typedef uint32_t           size_t;

#endif /* _TYPES_H_ */
