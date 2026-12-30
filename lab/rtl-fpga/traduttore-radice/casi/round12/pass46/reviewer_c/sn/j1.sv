// reads past the end of a wide vector, whose value is not defined, next to values that are
module j1(input clk, rst_n, input [95:0] d, input [4:0] i, input [5:0] n, input w, output logic [2:0] a, output logic [7:0] b, output logic [95:0] q, output logic [7:0] s);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '0; else if (w) q <= d; else q <= {q[88:0], q[95:89]};
  always_ff @(posedge clk) begin a <= q[i * 3 +: 3]; b <= i < 12 ? q[8 * i +: 8] : 8'(i + n); s <= s + (n < 40 ? {2'b0, n} : 8'd1); end
endmodule
