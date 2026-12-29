// generate array where each unit has several always blocks and unpacked array elements as registers; csr per unit; flat vector ports
module mac(input clk, rst, en, input signed [7:0] a, b, input [3:0] sh, output reg signed [19:0] acc, output reg z);
  reg signed [7:0] ar, br; reg signed [15:0] m; reg e1, e2;
  always @(posedge clk) if (rst) begin e1 <= 0; e2 <= 0; end else begin e1 <= en; e2 <= e1; end
  always @(posedge clk) if (en) begin ar <= a; br <= b; end
  always @(posedge clk) if (e1) m <= (ar * br) >>> sh;
  always @(posedge clk) if (rst) acc <= 0; else if (e2) acc <= acc + m;
  always @(*) z = acc == 0;
endmodule
module g4 #(parameter N = 32)(input clk, rst, input [N*N-1:0] en, input [N*8-1:0] a, b, input [3:0] sh, output [N*N*20-1:0] y, output [N*N-1:0] z);
  mac u [N*N-1:0] (.clk(clk), .rst(rst), .en(en), .a({N{a}}), .b({N{b}}), .sh(sh), .acc(y), .z(z));
endmodule
