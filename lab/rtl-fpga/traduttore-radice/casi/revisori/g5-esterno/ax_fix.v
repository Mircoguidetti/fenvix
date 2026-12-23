module q #(parameter OPT_LEN = 0) (input clk, input rst, input v, input [3:0] n, output reg last);
 reg eop;
 generate if (OPT_LEN != 0) begin
  always @(*) eop = (n == OPT_LEN-1);
 end else begin
                          
 end endgenerate
 always @(posedge clk) if (rst) last <= 1'b0; else if (v) last <= eop;
endmodule
