module s19(input clk, rst, input [7:0] d, output logic [7:0] q, output logic e); // unpacked struct with array and memory, function returning struct
 typedef struct { logic [7:0] f [4]; logic [1:0] w, r; logic [2:0] n; } q_t; q_t s, n;
 always_comb begin n = s; if (d[7]) begin n.f[s.w] = d; n.w = s.w + 1; n.n++; end if (d[0] && s.n != 0) begin n.r++; n.n--; end end
 always_ff @(posedge clk) if (rst) s <= '{f: '{default: '0}, default: '0}; else s <= n; assign q = s.f[s.r], e = s.n == 0; endmodule
