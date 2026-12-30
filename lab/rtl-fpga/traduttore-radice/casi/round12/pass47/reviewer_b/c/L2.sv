// delay line of 1500 words whose first place is a wire, one always_ff for each place; and one of 1500 bits written whole
module L2 #(parameter N = 1500) (input logic clk, rst, en, input logic [15:0] d, output logic [15:0] q, output logic o); logic [15:0] p [N+1]; assign p[0] = d; for (genvar i = 0; i < N; i++) begin : s always_ff @(posedge clk) if (rst) p[i+1] <= '0; else if (en) p[i+1] <= p[i] + 16'(i % 3); end assign q = p[N];
  logic [N-1:0] sr; always_ff @(posedge clk) if (rst) sr <= '0; else sr <= {sr[N-2:0], ^d}; assign o = sr[N-1];
endmodule
