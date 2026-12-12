# LineAwesomeRails

Use [Icons8 Line Awesome](https://github.com/icons8/line-awesome)'s SVGs in Rails.

## Usage

``` ruby
inline_line_awesome_svg(file_name, options={})
```

This method behaves similarly to [inline_svg](https://github.com/jamesmartin/inline_svg)'s inline_svg method, only bypasses sprockets / webpacker, using the file that is within this gem directly.

The rendered markup is kept per process, keyed by file name and options, so each icon is read and parsed once. Calls with `aria` are not kept: inline_svg gives their `<title>` and `<desc>` a random id, which must differ on every call. Neither are calls for a file this gem does not ship, so a file name from request input cannot grow the cache. The cache stops taking new entries at 1,000.
