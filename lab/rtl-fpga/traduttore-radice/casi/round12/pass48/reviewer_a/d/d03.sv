module cell_ (input clk, input c, d, output reg q); always @(posedge clk) q <= c ? d : ~d; endmodule
module t #(parameter N = 9)(input clk, rst_n, input [N-1:0] d, input [1:0] m, output [N-1:0] q, output reg [N-1:0] g, output w, output reg [3:0] k);
 wire [N:0] c; assign c[0] = m[0]; genvar i; generate for (i = 0; i < N; i = i + 1) begin : b wire x; xor #1 (x, d[i], c[i]); case (i % 3) 0: cell_ u(clk, x, d[i], q[i]); 1: begin reg r; always @(posedge clk or negedge rst_n) if (!rst_n) r <= 0; else r <= x; assign q[i] = r; end default: assign q[i] = b[i-1].x & x; endcase assign c[i+1] = c[i] ^ x; end endgenerate
 task tk(input [N-1:0] v, input integer s, output [N-1:0] o, inout [3:0] n); integer z; begin o = 0; for (z = 0; z < N; z = z + 1) if (z + s < N) begin o[z + s] = v[z]; n = n + v[z]; end end endtask
 always @(posedge clk) begin : pr reg [N-1:0] tt; k = 0; tk(d, m, tt, k); g <= tt ^ {N{m[1]}}; end
 bufif1 (w, d[0], m[0]); pulldown (w);
endmodule
