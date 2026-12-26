module w40l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [2][8];
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [5:0] flx = fl.x;
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 8; q++) begin v[0][q] <= '0; v[1][q] <= '0; end end
    else begin if (ad != 8) v[e][{1'b0,ad[4:1]}] <= d; end
  assign y = ({28'd0,(v[0][0] ^ (v[1][0] << 1))} << 0) ^ ({28'd0,(v[0][1] ^ (v[1][1] << 1))} << 5) ^ ({28'd0,(v[0][2] ^ (v[1][2] << 1))} << 10) ^ ({28'd0,(v[0][3] ^ (v[1][3] << 1))} << 15) ^ ({28'd0,(v[0][4] ^ (v[1][4] << 1))} << 20) ^ ({28'd0,(v[0][5] ^ (v[1][5] << 1))} << 25) ^ ({28'd0,(v[0][6] ^ (v[1][6] << 1))} << 2) ^ ({28'd0,(v[0][7] ^ (v[1][7] << 1))} << 7);
endmodule
module w40(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [95:0] y;
  w40l #(.IX(0),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  w40l #(.IX(8),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[32 +: 32]);
  w40l #(.IX(10),.g(2)) u2(clk, rst, e, ad ^ 2, d, y[64 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5 ^ {y[95:64],y[95:64]} >> 10;
endmodule
