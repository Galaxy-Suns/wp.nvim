# 利用 服务端 `wp-cli` 工具进行简单阅读和写新帖子的 nvim 插件

## 设置

```
require("wp").setup {
    config_file = "/path/to/config_file.lua"
}
```

`config_file` 返回 一个table 其必须包含这些字段

```lua
-- config_file.lua

return {
    host = "user@domain.com",               -- server host name 
    wp_location = "/var/www/wordpress",     -- wordpress path on server
    wp_cli_location = "/usr/local/bin/wp",  -- wp-cli on server
    tmp_dir = "/var/tmp/wp",                -- local tmp dir
    pandoc_path = "/usr/bin/pandoc",        -- local pandoc
    md2html_cmd = "/path/to/xxx",           -- local md to html translater, should be used as xxx blog.md, output html
    remote_tmp_dir = "/var/tmp/wp",         -- tmp dir on server
}
```

## 用法

- `:WordPress view` 从服务端同步所有帖子，并打开最新
- `:WordPress new` 开始写一篇帖子

## new 命令

其打开一个临时`edit.md`文件 将其视为两部分 标志区和内容区

* 标志区 传递给 `wp-cli` 的参数 如`--wp-title` `--user` `--wp-password`
* 内容区 真正会被转为html并发布的markdown部分
* 二者中间用 `---` 分割 第一个 `---` 以下都视为内容区

### 示例

```md
wp-title YOUR_TITLE_HERE
user YOUR_WORDPRESS_USER

wp-password YOUR_PASSWORD_FOR_THIS_BLOG


---

xxxx

some content

xxx

---

other content

...

```
