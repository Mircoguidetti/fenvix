module w1314l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output logic [31:0] y);
  struct packed {logic [2:0] h; logic [7:0] p; logic t;} st;
  typedef struct packed {logic [1:0] z; logic [1:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [1:0] flx = fl.x;
  function automatic logic [2:0] f(input logic [1:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin st <= '0; end
    else begin if ({ad >> 3, 1'b0} < 10) st.p[ad >> 3] <= d; end
  assign y = 32'(st);
endmodule
module w1314(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y;
  genvar k; generate for (k = 0; k < 1; k = k + 1) begin : G w1314l #(.IX(k*2),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate
  assign z = {y[31:0],y[31:0]} >> 0;
endmodule
