//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
logic [7:0] q [$]; always_ff @(posedge clk) begin if (e) q.push_back(a); if (w && q.size() > 0) y <= q.pop_front(); end assign z = 0;
endmodule
