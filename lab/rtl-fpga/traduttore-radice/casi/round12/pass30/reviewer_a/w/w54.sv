module w54l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [4:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [2][4];
  typedef struct packed {logic [1:0] z; logic [4:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [5:0] f(input logic [4:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 4; q++) begin v[0][q] <= '0; v[1][q] <= '0; end end
    else begin if (e || ad[4:3] < 4) v[e][IX] <= d; end
  always_comb begin y = 0; for (int q = 0; q < 4; q++) y = {y[27:0], y[31:28]} ^ {28'd0, (v[0][q] ^ {v[1][q][0],v[1][q][3:1]})}; end
endmodule
module w54(input clk, input rst, input e, input [4:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [3];
  w54l #(.IX(1),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0]);
  w54l #(.IX(6),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[1]);
  w54l #(.IX(1),.g(2)) u2(clk, rst, e, ad ^ 2, d, y[2]);
  assign z = {y[0],y[0]} >> 0 ^ {y[1],y[1]} >> 5 ^ {y[2],y[2]} >> 10;
endmodule
