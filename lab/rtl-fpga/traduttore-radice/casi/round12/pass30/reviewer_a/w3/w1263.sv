module w1263l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [2:0] ad, input [3:0] d, output logic [31:0] y);
  logic [19:0][1:0] v;
  typedef struct packed {logic [1:0] z; logic [2:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [2:0] flx = fl.x;
  function automatic logic [3:0] f(input logic [2:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (ad[2:0] < 11) v[f(ad)] <= d; end
  assign y = 32'(v);
endmodule
module w1263(input clk, input rst, input e, input [2:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y;
  w1263l #(.IX(20),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0;
endmodule
