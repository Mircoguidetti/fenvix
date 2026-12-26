module w42l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output logic [31:0] y);
  logic [15:0] v;
  typedef struct packed {logic [1:0] z; logic [1:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [1:0] flx = fl.x;
  function automatic logic [2:0] f(input logic [1:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (ad - 2 >= 2 && ad - 2 < 16) v[ad - 2] <= d; end
  assign y = 32'(v);
endmodule
module w42(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y;
  w42l #(.IX(0),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0;
endmodule
