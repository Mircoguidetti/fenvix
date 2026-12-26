module w28l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [11:0] ad, input [3:0] d, output logic [31:0] y);
  logic [2:0][1:0] v;
  typedef struct packed {logic [1:0] z; logic [11:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [11:0] flx = fl.x;
  function automatic logic [12:0] f(input logic [11:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (4'(ad + g) <= 4 && e) v[4'(ad + g)] <= d; end
  assign y = 32'(v);
endmodule
module w28(input clk, input rst, input e, input [11:0] ad, input [3:0] d, output [31:0] z);
  wire [95:0] y;
  w28l #(.IX(1),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  w28l #(.IX(1),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[32 +: 32]);
  w28l #(.IX(3),.g(2)) u2(clk, rst, e, ad ^ 2, d, y[64 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5 ^ {y[95:64],y[95:64]} >> 10;
endmodule
