module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 `define MX(x,y) ((x)>(y)?(x):(y))
 assign q = `MX(d,e), r = `MX(d+1,e);
endmodule
