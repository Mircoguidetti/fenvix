module w1267l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [3];
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [5:0] flx = fl.x;
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 3; q++) v[q] <= '0; end
    else begin if (!(flx >= 3)) v[flx][ad[0]] <= d; end
  assign y = ({28'd0,v[0]} << 0) ^ ({28'd0,v[1]} << 5) ^ ({28'd0,v[2]} << 10);
endmodule
module w1267(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [63:0] y;
  w1267l #(.IX(0),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  w1267l #(.IX(2),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[32 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5;
endmodule
