module w87l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [11:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0][1:0] v;
  typedef struct packed {logic [1:0] z; logic [11:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [12:0] f(input logic [11:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (e || fl.x < 3) v[fl.x] <= d; end
  assign y = 32'(v);
endmodule
module w87(input clk, input rst, input e, input [11:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [3];
  w87l #(.IX(0),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0]);
  w87l #(.IX(3),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[1]);
  w87l #(.IX(4),.g(2)) u2(clk, rst, e, ad ^ 2, d, y[2]);
  assign z = {y[0],y[0]} >> 0 ^ {y[1],y[1]} >> 5 ^ {y[2],y[2]} >> 10;
endmodule
