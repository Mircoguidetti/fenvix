module w1210l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  struct packed {logic [2:0] h; logic [2:0] p; logic t;} st;
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [5:0] flx = fl.x;
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin st <= '0; end
    else begin if (e || ad < 3) st.p[ad] <= d; end
  assign y = 32'(st);
endmodule
module w1210(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [63:0] y;
  genvar k; generate for (k = 0; k < 2; k = k + 1) begin : G w1210l #(.IX(k*5),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5;
endmodule
