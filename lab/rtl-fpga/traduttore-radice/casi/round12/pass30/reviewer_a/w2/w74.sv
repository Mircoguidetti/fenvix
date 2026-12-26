module w74l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [2][20];
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [5:0] flx = fl.x;
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 20; q++) begin v[0][q] <= '0; v[1][q] <= '0; end end
    else begin if (e || ad ^ 0 < 20) v[e][ad ^ 0] <= d; end
  assign y = ({28'd0,(v[0][0] ^ (v[1][0] << 1))} << 0) ^ ({28'd0,(v[0][1] ^ (v[1][1] << 1))} << 5) ^ ({28'd0,(v[0][2] ^ (v[1][2] << 1))} << 10) ^ ({28'd0,(v[0][3] ^ (v[1][3] << 1))} << 15) ^ ({28'd0,(v[0][4] ^ (v[1][4] << 1))} << 20) ^ ({28'd0,(v[0][5] ^ (v[1][5] << 1))} << 25) ^ ({28'd0,(v[0][6] ^ (v[1][6] << 1))} << 2) ^ ({28'd0,(v[0][7] ^ (v[1][7] << 1))} << 7) ^ ({28'd0,(v[0][8] ^ (v[1][8] << 1))} << 12) ^ ({28'd0,(v[0][9] ^ (v[1][9] << 1))} << 17) ^ ({28'd0,(v[0][10] ^ (v[1][10] << 1))} << 22) ^ ({28'd0,(v[0][11] ^ (v[1][11] << 1))} << 27) ^ ({28'd0,(v[0][12] ^ (v[1][12] << 1))} << 4) ^ ({28'd0,(v[0][13] ^ (v[1][13] << 1))} << 9) ^ ({28'd0,(v[0][14] ^ (v[1][14] << 1))} << 14) ^ ({28'd0,(v[0][15] ^ (v[1][15] << 1))} << 19) ^ ({28'd0,(v[0][16] ^ (v[1][16] << 1))} << 24) ^ ({28'd0,(v[0][17] ^ (v[1][17] << 1))} << 1) ^ ({28'd0,(v[0][18] ^ (v[1][18] << 1))} << 6) ^ ({28'd0,(v[0][19] ^ (v[1][19] << 1))} << 11);
endmodule
module w74(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [95:0] y;
  genvar k; generate for (k = 0; k < 3; k = k + 1) begin : G w74l #(.IX(k*19),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5 ^ {y[95:64],y[95:64]} >> 10;
endmodule
