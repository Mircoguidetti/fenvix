module l1(input clk, we, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] m[8]; always_latch if (we & !clk) m[a[2:0]] = b; assign q = m[a[5:3]];
logic [7:0] n[4]; always_latch for (int i = 0; i < 4; i++) if (we && a[1:0] == i) n[i] = b; assign r = n[b[1:0]];
always_ff @(posedge clk) s <= m[b[2:0]] ^ n[a[7:6]];
endmodule
