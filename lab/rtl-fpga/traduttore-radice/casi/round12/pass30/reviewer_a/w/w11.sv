module w11l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output logic [31:0] y);
  struct packed {logic [2:0] h; logic [7:0] p; logic t;} st;
  typedef struct packed {logic [1:0] z; logic [5:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [6:0] f(input logic [5:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin st <= '0; end
    else begin if (f(ad) < 9) st.p[f(ad)] <= d; end
  assign y = 32'(st);
endmodule
module w11(input clk, input rst, input e, input [5:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [1];
  w11l #(.IX(0),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0]);
  assign z = {y[0],y[0]} >> 0;
endmodule
