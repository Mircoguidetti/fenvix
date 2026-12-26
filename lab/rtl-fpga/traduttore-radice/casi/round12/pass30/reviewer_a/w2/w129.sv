module w129l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [12];
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [5:0] flx = fl.x;
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 12; q++) v[q] <= '0; end
    else begin if (!(ad % 12 >= 12)) v[ad % 12] <= d; end
  assign y = ({28'd0,v[0]} << 0) ^ ({28'd0,v[1]} << 5) ^ ({28'd0,v[2]} << 10) ^ ({28'd0,v[3]} << 15) ^ ({28'd0,v[4]} << 20) ^ ({28'd0,v[5]} << 25) ^ ({28'd0,v[6]} << 2) ^ ({28'd0,v[7]} << 7) ^ ({28'd0,v[8]} << 12) ^ ({28'd0,v[9]} << 17) ^ ({28'd0,v[10]} << 22) ^ ({28'd0,v[11]} << 27);
endmodule
module w129(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [63:0] y;
  w129l #(.IX(12),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  w129l #(.IX(1),.g(1)) u1(clk, rst, e, ad ^ 1, d, y[32 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5;
endmodule
