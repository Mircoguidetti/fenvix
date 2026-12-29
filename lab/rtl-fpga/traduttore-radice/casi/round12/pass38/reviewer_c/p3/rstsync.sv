module rstsync(input logic clk, rst_n, input logic sft, input logic [3:0] d, output logic [3:0] q, output logic r);
  logic [1:0] s; wire arst_n = rst_n & ~sf_q; logic sf_q; always_ff @(posedge clk or negedge rst_n) if (!rst_n) sf_q <= 0; else sf_q <= sft;
  always_ff @(posedge clk or negedge arst_n) if (!arst_n) s <= 0; else s <= {s[0],1'b1}; wire rs = s[1];
  always_ff @(posedge clk or negedge rs) if (!rs) q <= 4'h5; else q <= q + d; assign r = rs;
endmodule
