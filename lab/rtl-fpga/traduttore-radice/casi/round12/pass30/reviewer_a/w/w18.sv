module w18l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output logic [31:0] y);
  logic [5:2] v;
  typedef struct packed {logic [1:0] z; logic [1:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [2:0] f(input logic [1:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (!(ad[1:1] >= 5)) v[{1'b0,ad[1:1]}] <= d; end
  assign y = 32'(v);
endmodule
module w18(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [3];
  w18l #(.IX(2),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0]);
  w18l #(.IX(1),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[1]);
  w18l #(.IX(2),.g(2)) u2(clk, rst, e, ad ^ 2, d, y[2]);
  assign z = {y[0],y[0]} >> 0 ^ {y[1],y[1]} >> 5 ^ {y[2],y[2]} >> 10;
endmodule
