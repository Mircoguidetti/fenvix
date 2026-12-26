module w159l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [2:0] ad, input [3:0] d, output logic [31:0] y);
  logic [9:2] v;
  typedef struct packed {logic [1:0] z; logic [2:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [2:0] flx = fl.x;
  function automatic logic [3:0] f(input logic [2:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (ad[2:1] >= 3 && ad[2:1] < 8) v[{1'b0,ad[2:1]}] <= d; end
  assign y = 32'(v);
endmodule
module w159(input clk, input rst, input e, input [2:0] ad, input [3:0] d, output [31:0] z);
  wire [63:0] y;
  w159l #(.IX(10),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  w159l #(.IX(7),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[32 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5;
endmodule
