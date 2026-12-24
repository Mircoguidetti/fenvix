// (c) x
/* long
 comment */

`ifndef _D_VH_ // guard
  `define _D_VH_ 1

`ifndef INC
 `define INC 8'd3
`endif
`ifndef CHECK
 `define CHECK(c) if (!(c)) $error("bad");
`endif
`endif // _D_VH_
// eof
