//# def
`define ADD(a, b) a + b
`define STR(x) `"x`"
`define CAT(a, b) a``b
`define EMPTY
`ifndef FOO
`define FOO 3
`elsif BAR
`define FOO 4
`endif
module t(input clk, input [7:0] a, output [7:0] o, output [15:0] p); wire [7:0] xy = a * 3; assign o = `ADD(a, 1) * `FOO `EMPTY; assign p = {`CAT(x, y), 8'(`STR(ab) == "ab")};
`undef FOO
`ifdef FOO
assign p = 0;
`endif
`ifdef VERILATOR
wire q = 1;
`endif
`ifdef SYNTHESIS
wire q = 2;
`endif
endmodule
