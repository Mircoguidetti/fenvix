module f17(input clk, input v, input [7:0] d, output logic [7:0] q); logic [7:0] f [$:7]; always_ff @(posedge clk) begin if (v) f.push_back(d); else if (f.size()>0) q <= f.pop_front(); end endmodule
