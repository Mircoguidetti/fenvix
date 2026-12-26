module w127l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [2][3];
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 3; q++) begin v[0][q] <= '0; v[1][q] <= '0; end end
    else begin if (ad[1:0] <= 3 && e) v[e][ad * 1] <= d; end
  always_comb begin y = 0; for (int q = 0; q < 3; q++) y = {y[27:0], y[31:28]} ^ {28'd0, (v[0][q] ^ {v[1][q][0],v[1][q][3:1]})}; end
endmodule
module w127(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [2];
  for (genvar k = 0; k < 2; k++) begin : G w127l #(.IX(k*2),.g(k)) u(clk, rst, e, ad, d ^ k, y[k]); end
  assign z = {y[0],y[0]} >> 0 ^ {y[1],y[1]} >> 5;
endmodule
