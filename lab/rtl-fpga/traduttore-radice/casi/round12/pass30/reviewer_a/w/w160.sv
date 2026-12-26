module w160l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [3];
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 3; q++) v[q] <= '0; end
    else begin if (f(ad) >= 3 && f(ad) < 4) v[f(ad)] <= d; end
  always_comb begin y = 0; for (int q = 0; q < 3; q++) y = {y[27:0], y[31:28]} ^ {28'd0, v[q]}; end
endmodule
module w160(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [2];
  w160l #(.IX(0),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0]);
  w160l #(.IX(2),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[1]);
  assign z = {y[0],y[0]} >> 0 ^ {y[1],y[1]} >> 5;
endmodule
