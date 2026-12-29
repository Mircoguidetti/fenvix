module k3(input clk, input rst_n, input [7:0] d, input s, output logic [7:0] q, output [7:0] y, output logic [3:0] n);
logic [3:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= c + 1; wire k = s ? c[1] : c[0]; always_ff @(posedge k or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d; always_ff @(negedge k) n <= q[3:0] ^ c; assign y = k ? q : ~q;
endmodule
