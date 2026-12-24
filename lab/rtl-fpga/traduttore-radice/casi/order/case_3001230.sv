module case_3001230(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [8:0] p);
  reg a1 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) a1 = 0; else a1 = ~a1;
  assign h2 = d[3] & h3;
  assign h3 = (en | (a1 ^ e[2])) | h2;
  wire [5:0] w5 = d;
  reg [5:0] ram8 [0:3]; wire [2:0] ram8_a = (d & w5); wire [2:0] ram8_b = (d ^ e); wire [5:0] ram8_d = (w5 - d); wire [5:0] ram8_e = (e + 6'd0); reg [5:0] rd9;
  always @(posedge clk) if (h3) ram8[ram8_a][1:0] <= ram8_d[1:0];
endmodule
