module os_queue(input clk, input [7:0] a, output logic [31:0] y); int k[$]; always @(posedge clk) begin k.push_back(a); if (k.size() > 3) void'(k.pop_front()); y <= k[0]; end endmodule
