/**
 * 作用：馆长端大盘数据访问层占位（SQL 在 director.xml）。
 */
package com.library.dao;

import org.springframework.stereotype.Repository;

@Repository
public class DirectorDao {
    // SQL 全部由 director.xml 提供，调用通过 SqlSessionTemplate 命名空间实现。
}
