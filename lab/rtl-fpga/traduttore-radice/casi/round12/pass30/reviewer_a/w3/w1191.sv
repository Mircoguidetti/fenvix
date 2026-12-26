module w1191l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [8];
  typedef struct packed {logic [1:0] z; logic [3:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [3:0] flx = fl.x;
  function automatic logic [4:0] f(input logic [3:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 8; q++) v[q] <= '0; end
    else begin if ({ad[1:0], 1'b0} < 18) v[ad >> 0][ad[0]] <= d; end
  assign y = ({28'd0,v[0]} << 0) ^ ({28'd0,v[1]} << 5) ^ ({28'd0,v[2]} << 10) ^ ({28'd0,v[3]} << 15) ^ ({28'd0,v[4]} << 20) ^ ({28'd0,v[5]} << 25) ^ ({28'd0,v[6]} << 2) ^ ({28'd0,v[7]} << 7);
endmodule
module w1191(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output [31:0] z);
  wire [63:0] y;
  genvar k; generate for (k = 0; k < 2; k = k + 1) begin : G w1191l #(.IX(k*8),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5;
endmodule
