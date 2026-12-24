//clk M4c clk=2
module M4c(input clk, rst_n, input we, input [7:0] wd, output [7:0] r);
  logic [7:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c[3:0] <= 0; else if (we) c[3:0] <= wd[3:0];
  assign c[7:4] = 4'h5; assign r = c;
endmodule
