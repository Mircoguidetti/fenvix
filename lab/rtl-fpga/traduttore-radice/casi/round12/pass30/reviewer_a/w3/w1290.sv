module w1290l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v [20];
  typedef struct packed {logic [1:0] z; logic [3:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [3:0] flx = fl.x;
  function automatic logic [4:0] f(input logic [3:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin for (int q = 0; q < 20; q++) v[q] <= '0; end
    else begin if (ad[3:3] <= 19 && e) v[{ad[3:3], g[0]}][1:0] <= d; end
  assign y = ({28'd0,v[0]} << 0) ^ ({28'd0,v[1]} << 5) ^ ({28'd0,v[2]} << 10) ^ ({28'd0,v[3]} << 15) ^ ({28'd0,v[4]} << 20) ^ ({28'd0,v[5]} << 25) ^ ({28'd0,v[6]} << 2) ^ ({28'd0,v[7]} << 7) ^ ({28'd0,v[8]} << 12) ^ ({28'd0,v[9]} << 17) ^ ({28'd0,v[10]} << 22) ^ ({28'd0,v[11]} << 27) ^ ({28'd0,v[12]} << 4) ^ ({28'd0,v[13]} << 9) ^ ({28'd0,v[14]} << 14) ^ ({28'd0,v[15]} << 19) ^ ({28'd0,v[16]} << 24) ^ ({28'd0,v[17]} << 1) ^ ({28'd0,v[18]} << 6) ^ ({28'd0,v[19]} << 11);
endmodule
module w1290(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output [31:0] z);
  wire [95:0] y;
  genvar k; generate for (k = 0; k < 3; k = k + 1) begin : G w1290l #(.IX(k*22),.g(k)) u(clk, rst, e, ad, d ^ k, y[32*k +: 32]); end endgenerate
  assign z = {y[31:0],y[31:0]} >> 0 ^ {y[63:32],y[63:32]} >> 5 ^ {y[95:64],y[95:64]} >> 10;
endmodule
