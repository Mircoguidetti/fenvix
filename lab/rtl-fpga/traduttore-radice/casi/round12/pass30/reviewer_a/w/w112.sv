module w112l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [11:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [2][8];
  typedef struct packed {logic [1:0] z; logic [11:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [12:0] f(input logic [11:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 8; q++) begin v[0][q] <= '0; v[1][q] <= '0; end end
    else begin if ({{ad[3],ad[7:3]}, 1'b0} < 14) v[e][{ad[3],ad[7:3]}] <= d; end
  always_comb begin y = 0; for (int q = 0; q < 8; q++) y = {y[27:0], y[31:28]} ^ {28'd0, (v[0][q] ^ {v[1][q][0],v[1][q][3:1]})}; end
endmodule
module w112(input clk, input rst, input e, input [11:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [1];
  for (genvar k = 0; k < 1; k++) begin : G w112l #(.IX(k*10),.g(k)) u(clk, rst, e, ad, d ^ k, y[k]); end
  assign z = {y[0],y[0]} >> 0;
endmodule
