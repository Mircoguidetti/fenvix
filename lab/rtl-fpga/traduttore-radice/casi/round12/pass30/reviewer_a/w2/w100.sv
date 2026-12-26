module w100l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [4:0] ad, input [3:0] d, output logic [31:0] y);
  struct packed {logic [2:0] h; logic [3:0] p; logic t;} st;
  typedef struct packed {logic [1:0] z; logic [4:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [4:0] flx = fl.x;
  function automatic logic [5:0] f(input logic [4:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin st <= '0; end
    else begin if (IX + g < 3) st.p[IX + g] <= d; end
  assign y = 32'(st);
endmodule
module w100(input clk, input rst, input e, input [4:0] ad, input [3:0] d, output [31:0] z);
  wire [95:0] y;
  w100l #(.IX(2),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  w100l #(.IX(0),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[32 +: 32]);
  w100l #(.IX(6),.g(2)) u2(clk, rst, e, ad ^ 2, d, y[64 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5 ^ {y[95:64],y[95:64]} >> 10;
endmodule
