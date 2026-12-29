module t(input clk, input [3:0] d, output logic [3:0] q, output logic [7:0] n); string s; always_ff @(posedge clk) begin s = $sformatf("%d", n++); $display(s); q <= n[3:0] ^ d; end endmodule
