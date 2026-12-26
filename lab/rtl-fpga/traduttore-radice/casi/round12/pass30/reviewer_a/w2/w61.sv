module w61l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [2:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [2][8];
  typedef struct packed {logic [1:0] z; logic [2:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [2:0] flx = fl.x;
  function automatic logic [3:0] f(input logic [2:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 8; q++) begin v[0][q] <= '0; v[1][q] <= '0; end end
    else begin if (e || ad[2:2] < 8) v[e][ad % 9] <= d; end
  assign y = ({28'd0,(v[0][0] ^ (v[1][0] << 1))} << 0) ^ ({28'd0,(v[0][1] ^ (v[1][1] << 1))} << 5) ^ ({28'd0,(v[0][2] ^ (v[1][2] << 1))} << 10) ^ ({28'd0,(v[0][3] ^ (v[1][3] << 1))} << 15) ^ ({28'd0,(v[0][4] ^ (v[1][4] << 1))} << 20) ^ ({28'd0,(v[0][5] ^ (v[1][5] << 1))} << 25) ^ ({28'd0,(v[0][6] ^ (v[1][6] << 1))} << 2) ^ ({28'd0,(v[0][7] ^ (v[1][7] << 1))} << 7);
endmodule
module w61(input clk, input rst, input e, input [2:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y;
  genvar k; generate for (k = 0; k < 1; k = k + 1) begin : G w61l #(.IX(k*7),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate
  assign z = {y[31:0],y[31:0]} >> 0;
endmodule
