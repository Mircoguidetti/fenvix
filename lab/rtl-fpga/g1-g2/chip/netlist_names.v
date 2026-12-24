// round 33 (MEDIUM): instances with escaped names of a netlist, u[0] and u[2] without a u[1]: not an instance array
module nln_leaf(input clk, input [7:0] a, output reg [7:0] y);
  initial y = 8'd0;
  always @(posedge clk) y <= a + 8'd1;
endmodule
module nln(input clk, input [7:0] d, output reg [7:0] q);
  wire [7:0] t1, t2;
  nln_leaf \u[0] (.clk(clk), .a(d), .y(t1));
  nln_leaf \u[2] (.clk(clk), .a(t1), .y(t2));
  initial q = 8'd0;
  always @(posedge clk) q <= t2;
endmodule
