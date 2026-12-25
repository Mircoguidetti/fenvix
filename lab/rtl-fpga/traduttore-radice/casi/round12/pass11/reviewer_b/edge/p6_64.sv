// top=t
module fifo #(parameter W=64, D=8)(input clk, rst_n, input [W-1:0] wd, input we, re, output logic [W-1:0] rd, output logic e, f); logic [W-1:0] m[D]; logic [$clog2(D):0] w, r; assign e=w==r, f=w-r==D; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {w,r}<='0; else begin w<=w+(we&~f); r<=r+(re&~e); end always_ff @(posedge clk) begin if (we&~f) m[w[$clog2(D)-1:0]]<=wd; if (re&~e) rd<=m[r[$clog2(D)-1:0]]; end endmodule
module t(input clk, rst_n, input [63:0] d, input [7:0] k, input l, input [8:0] zz, we, re, output [63:0] o, output e, f); fifo u(clk,rst_n,d,we,re,o,e,f); endmodule
