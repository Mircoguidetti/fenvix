package cfg; typedef struct packed {logic [63:0] base; int unsigned ways;} c_t; function automatic c_t mk(int w); mk.base=64'd2; mk.ways=w; endfunction localparam c_t C=mk(4); endpackage
module gran #(parameter cfg::c_t K=cfg::C)(input [5:0] n, output [63:0] size, output [63:0] mask); assign size=K.base**n; assign mask=(K.base**n)-64'd1; endmodule
module t(input clk, input [5:0] n, output [63:0] s,m); gran u(.n,.size(s),.mask(m)); endmodule
