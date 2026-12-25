// a register with an asynchronous reset, in an instance, and two others: only the first one has no name with firtool_names.py
module late(input clk, input rst, input d, output reg o); always @(posedge clk or posedge rst) if (rst) o <= 0; else o <= d; endmodule
module arst(input clk, input rst, input d, output reg q, output o); reg b; late u(clk, rst, d, o);
  always @(posedge clk) begin b <= d; if (rst) q <= 0; else q <= b; end endmodule
