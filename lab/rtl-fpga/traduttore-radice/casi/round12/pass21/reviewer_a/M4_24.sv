module c #(parameter logic [63:0] X = 0)(input [31:0] s, output [31:0] g); assign g = s ^ X[31:0]; endmodule
module t(input clk, input [31:0] s, output [31:0] g);
  localparam int A0 = 100000;
  localparam int A1 = A0 - A0 / 8;
  localparam int A2 = A1 - A1 / 8;
  localparam int A3 = A2 - A2 / 8;
  localparam int A4 = A3 - A3 / 8;
  localparam int A5 = A4 - A4 / 8;
  localparam int A6 = A5 - A5 / 8;
  localparam int A7 = A6 - A6 / 8;
  localparam int A8 = A7 - A7 / 8;
  localparam int A9 = A8 - A8 / 8;
  localparam int A10 = A9 - A9 / 8;
  localparam int A11 = A10 - A10 / 8;
  localparam int A12 = A11 - A11 / 8;
  localparam int A13 = A12 - A12 / 8;
  localparam int A14 = A13 - A13 / 8;
  localparam int A15 = A14 - A14 / 8;
  localparam int A16 = A15 - A15 / 8;
  localparam int A17 = A16 - A16 / 8;
  localparam int A18 = A17 - A17 / 8;
  localparam int A19 = A18 - A18 / 8;
  localparam int A20 = A19 - A19 / 8;
  localparam int A21 = A20 - A20 / 8;
  localparam int A22 = A21 - A21 / 8;
  localparam int A23 = A22 - A22 / 8;
  c #(.X(A23 * 2)) u(s, g);
endmodule
