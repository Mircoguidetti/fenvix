module w89l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  logic [4:2] v;
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [5:0] flx = fl.x;
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (e || ad[4:1] < 3) v[ad] <= d; end
  assign y = 32'(v);
endmodule
module w89(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [63:0] y;
  genvar k; generate for (k = 0; k < 2; k = k + 1) begin : G w89l #(.IX(k*5),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5;
endmodule
