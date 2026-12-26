module w9l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [8];
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 8; q++) v[q] <= '0; end
    else begin if (ad[3:1] < 7) v[ad[3:1]][ad[0]] <= d; end
  always_comb begin y = 0; for (int q = 0; q < 8; q++) y = {y[27:0], y[31:28]} ^ {28'd0, v[q]}; end
endmodule
module w9(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [1];
  for (genvar k = 0; k < 1; k++) begin : G w9l #(.IX(k*10),.g(k)) u(clk, rst, e, ad, d ^ k, y[k]); end
  assign z = {y[0],y[0]} >> 0;
endmodule
