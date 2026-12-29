// async reset loading from the wire element; descending range; undriven tail
module mx4 #(parameter N=4)(input clk, input rst_n, input [N-1:0] en, input [11:0] d, output logic [11:0] q [N], output logic [11:0] t);
 logic [11:0] h [N+1:0];
 assign h[N] = d;
 for (genvar i=N-1;i>=0;i--) begin
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) h[i] <= 12'(i*3+1); else if (en[i]) h[i] <= h[i+1] - h[N];
  assign q[i] = h[i]; end
 assign t = h[N+1];
endmodule
