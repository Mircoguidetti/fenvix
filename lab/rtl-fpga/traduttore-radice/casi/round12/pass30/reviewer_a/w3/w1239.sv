module w1239l #(parameter int IX = 0, parameter int g = 0)(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output logic [31:0] y);
  struct packed {logic [2:0] h; logic [2:0] p; logic t;} st;
  typedef struct packed {logic [1:0] z; logic [3:0] x;} F; F fl; assign fl = {2'd1, ad}; wire [3:0] flx = fl.x;
  function automatic logic [4:0] f(input logic [3:0] q); return q + 1'b1; endfunction
  always_ff @(posedge clk) if (rst) begin st <= '0; end
    else begin if (e || $unsigned(ad) < 4) st.p[$unsigned(ad)] <= d; end
  assign y = 32'(st);
endmodule
module w1239(input clk, input rst, input e, input [3:0] ad, input [3:0] d, output [31:0] z);
  wire [31:0] y;
  w1239l #(.IX(2),.g(0)) u0(clk, rst, e, ad ^ 0, d, y[0 +: 32]);
  assign z = {y[31:0],y[31:0]} >> 0;
endmodule
