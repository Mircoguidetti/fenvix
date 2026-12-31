module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] q[$]; always_comb begin q = {}; q.push_back(a); y = q.pop_front(); end
endmodule
