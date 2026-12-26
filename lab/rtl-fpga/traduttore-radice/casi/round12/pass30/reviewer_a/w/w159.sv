module w159l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [2:0] ad, input [3:0] d, output logic [31:0] y);
  logic [9:2] v;
  typedef struct packed {logic [1:0] z; logic [2:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [3:0] f(input logic [2:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (ad[2:1] >= 3 && ad[2:1] < 8) v[{1'b0,ad[2:1]}] <= d; end
  assign y = 32'(v);
endmodule
module w159(input clk, input rst, input e, input [2:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [3];
  for (genvar k = 0; k < 3; k++) begin : G w159l #(.IX(k*1),.g(k)) u(clk, rst, e, ad, d ^ k, y[k]); end
  assign z = {y[0],y[0]} >> 0 ^ {y[1],y[1]} >> 5 ^ {y[2],y[2]} >> 10;
endmodule
