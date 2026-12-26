module w143l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output logic [31:0] y);
  logic [3:0] v;
  typedef struct packed {logic [1:0] z; logic [1:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [2:0] f(input logic [1:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin v <= '0; end
    else begin if (!(ad[1:1] >= 5)) v[ad] <= d; end
  assign y = 32'(v);
endmodule
module w143(input clk, input rst, input e, input [1:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [1];
  for (genvar k = 0; k < 1; k++) begin : G w143l #(.IX(k*4),.g(k)) u(clk, rst, e, ad, d ^ k, y[k]); end
  assign z = {y[0],y[0]} >> 0;
endmodule
