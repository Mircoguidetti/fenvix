module w73l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [2][5];
  typedef struct packed {logic [1:0] z; logic [1:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [1:0] flx = fl.x;
  function automatic logic [2:0] f(input logic [1:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 5; q++) begin v[0][q] <= '0; v[1][q] <= '0; end end
    else begin if ({ad ^ 3, 1'b0} < 6) v[e][ad ^ 3] <= d; end
  assign y = ({28'd0,(v[0][0] ^ (v[1][0] << 1))} << 0) ^ ({28'd0,(v[0][1] ^ (v[1][1] << 1))} << 5) ^ ({28'd0,(v[0][2] ^ (v[1][2] << 1))} << 10) ^ ({28'd0,(v[0][3] ^ (v[1][3] << 1))} << 15) ^ ({28'd0,(v[0][4] ^ (v[1][4] << 1))} << 20);
endmodule
module w73(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y;
  w73l #(.IX(4),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0;
endmodule
