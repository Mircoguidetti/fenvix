module memory_pieces_half_new(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [11:0] o, output [4:0] p);
  reg a2 = 0; always @(posedge clk) a2 = ~a2;
  wire b4 = a2;
  reg [5:0] ram5 [0:3]; wire [2:0] ram5_a = (d | 6'd63); wire [2:0] ram5_b = (d | 6'd63); wire [5:0] ram5_d = (e - e); wire [5:0] ram5_e = (e & 6'd5); reg [5:0] rd6;
  always @(posedge clk) if (b4) ram5[ram5_a][1:0] <= ram5_d[1:0];
endmodule
