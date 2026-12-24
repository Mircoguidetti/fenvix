module tp1(input clk, input [1:0] a, b, input [2:0] p, input d, e, input [7:0] y, output [31:0] q);
  logic [7:0] m [4];
  always @(posedge clk) if (e) m[a] <= y;
  always @(posedge clk) m[b][p] <= d;
  assign q = {m[3],m[2],m[1],m[0]};
endmodule
module tp2(input clk, input [1:0] a, b, input [2:0] p, input d, e, input [7:0] y, output [7:0] q);
  logic [7:0] m [64];
  always @(posedge clk) m[{4'b0,b}][p] <= d;
  always @(posedge clk) if (e) m[{4'b0,a}] <= y;
  assign q = m[{4'b0,a}];
endmodule
module tp3(input clk, input [1:0] a, b, input [2:0] p, q, input d, e, output [31:0] o);
  logic [7:0] m [4];
  always @(posedge clk) begin m[b][p] <= d; m[a][q] <= e; end
  assign o = {m[3],m[2],m[1],m[0]};
endmodule
module tp4(input clk, input [2:0] p, input d, input [7:0] y, output logic [7:0] m);
  always @(posedge clk) begin m[p] <= d; m = y; end
endmodule
module tp5(input clk, input [1:0] a, input [2:0] p, input d, input [7:0] y, output [7:0] q);
  logic [7:0] m [4]; 
  always @(posedge clk) begin m[a][p] <= d; if (d) m[a][3:0] <= y[3:0]; end
  assign q = m[a];
endmodule
