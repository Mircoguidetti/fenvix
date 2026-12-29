// frame buffer of 512K bytes with a small address generator and a palette mode register
module t(input clk, rst, input we, input [18:0] wa, input [7:0] wd, input [2:0] mode, input [15:0] cfg, input cw, output reg [7:0] px, output reg [18:0] ra, output reg [23:0] rgb, output reg [15:0] c0);
  reg [7:0] fb [0:524287]; reg [7:0] p2; reg [15:0] c1;
  always @(posedge clk) begin if (we) fb[wa] <= wd; px <= fb[ra]; p2 <= px; if (cw) case (cfg[15:12]) 4'h3: c0 <= cfg; 4'h7: c1 <= cfg; endcase
    if (rst) ra <= 0; else if (ra == 19'd307199) ra <= c1[0] ? 19'd4096 : 0; else ra <= ra + 1;
    case (mode) 0: rgb <= {3{px}}; 1: rgb <= {px[7:5], 5'd0, px[4:2], 5'd0, px[1:0], 6'd0}; 2: rgb <= px == 8'hff && p2 == 8'h55 ? 24'hff00ff : {px, p2, px ^ p2}; 3: rgb <= rgb + px; 4: rgb <= c0 > {px, p2} ? 24'h1 : 24'h2; default: rgb <= 0; endcase end
endmodule
