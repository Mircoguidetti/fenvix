module w79l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [4:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [4];
  typedef struct packed {logic [1:0] z; logic [4:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [5:0] f(input logic [4:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 4; q++) v[q] <= '0; end
    else begin if (e || $unsigned(ad) < 4) v[$unsigned(ad)] <= d; end
  always_comb begin y = 0; for (int q = 0; q < 4; q++) y = {y[27:0], y[31:28]} ^ {28'd0, v[q]}; end
endmodule
module w79(input clk, input rst, input e, input [4:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [1];
  for (genvar k = 0; k < 1; k++) begin : G w79l #(.IX(k*6),.g(k)) u(clk, rst, e, ad, d ^ k, y[k]); end
  assign z = {y[0],y[0]} >> 0;
endmodule
