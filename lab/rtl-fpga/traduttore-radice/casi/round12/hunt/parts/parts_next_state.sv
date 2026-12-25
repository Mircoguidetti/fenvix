module parts_next_state(input logic clk, input logic rst_n, input logic c, input logic [7:0] a, output logic [7:0] q);
  logic [7:0] n;
  assign n[0] = a[0] ^ q[0];
  always_comb begin n[7:1] = q[7:1]; if (n[0] && c) n[7:1] = q[7:1] + 7'd1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= n;
endmodule
