module w66l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output logic [31:0] y);
  struct packed {logic [2:0] h; logic [2:0] p; logic t;} st;
  typedef struct packed {logic [1:0] z; logic [3:0] x;} F; F fl; assign fl = {2'd1, ad};
  function automatic logic [4:0] f(input logic [3:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin st <= '0; end
    else begin if ({ad * 2, 1'b0} < 4) st.p[ad * 2] <= d; end
  assign y = 32'(st);
endmodule
module w66(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y [1];
  w66l #(.IX(5),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0]);
  assign z = {y[0],y[0]} >> 0;
endmodule
