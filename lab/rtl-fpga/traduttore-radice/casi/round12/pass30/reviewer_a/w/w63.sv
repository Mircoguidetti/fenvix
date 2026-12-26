module w63l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [4:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [8];
  typedef struct packed {logic [1:0] z; logic [4:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [5:0] f(input logic [4:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 8; q++) v[q] <= '0; end
    else begin if (IX <= 8 && e) v[IX] <= d; end
  always_comb begin y = 0; for (int q = 0; q < 8; q++) y = {y[27:0], y[31:28]} ^ {28'd0, v[q]}; end
endmodule
module w63(input clk, input rst, input e, input [4:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [2];
  w63l #(.IX(10),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0]);
  w63l #(.IX(8),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[1]);
  assign z = {y[0],y[0]} >> 0 ^ {y[1],y[1]} >> 5;
endmodule
