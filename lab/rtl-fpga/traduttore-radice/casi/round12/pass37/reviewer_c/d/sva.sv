module sva #(parameter int N=4, parameter real F=3.3, parameter string M="FAST") (input logic clk, rst_n, input logic [N-1:0] req, output logic [N-1:0] gnt, input logic [7:0] a, output logic [7:0] q, output logic e);
 localparam int L = int'($ceil(F*2.0)); localparam int K = $rtoi(F*10.0); if (M == "FAST") begin : f always_ff @(posedge clk) q <= a + L + K; end else begin : s always_ff @(posedge clk) q <= a; end
 if (N < 1) $error("bad N"); let onehot0(x) = (x & (x-1)) == 0;
 logic [$clog2(N)-1:0] p; always_comb begin gnt = '0; for (int i=0;i<N;i++) begin automatic logic [$clog2(N)-1:0] j = p + i; if (req[j]) begin gnt[j] = 1; break; end end end
 always_ff @(posedge clk iff rst_n or negedge rst_n) if (!rst_n) p <= 0; else if (|gnt) for (int i=0;i<N;i++) if (gnt[i]) p <= i+1;
 assert property (@(posedge clk) disable iff (!rst_n) $onehot0(gnt)); a1: assert property (@(posedge clk) disable iff (!rst_n) |req |=> $past(|gnt)) else $error("x"); cover property (@(posedge clk) req == '1);
 assign e = onehot0(gnt) && a inside {[8'd3:8'd9], 8'h1?, 8'd200};
endmodule
