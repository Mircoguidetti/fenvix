module w147l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [11:0] ad, input [3:0] d, output logic [31:0] y);
  logic [11:0][1:0] v;
  typedef struct packed {logic [1:0] z; logic [11:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [11:0] flx = fl.x;
  function automatic logic [12:0] f(input logic [11:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if ({ad[7:3], 1'b0} < 22) v[{ad[3],ad[7:3]}] <= d; end
  assign y = 32'(v);
endmodule
module w147(input clk, input rst, input e, input [11:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y;
  genvar k; generate for (k = 0; k < 1; k = k + 1) begin : G w147l #(.IX(k*11),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate
  assign z = {y[31:0],y[31:0]} >> 0;
endmodule
