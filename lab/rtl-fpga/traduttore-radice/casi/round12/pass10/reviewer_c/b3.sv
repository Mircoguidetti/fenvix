module b3(input clk, input [7:0] a, b, input [4:0] s, input [31:0] x, output logic [7:0] y);
 always_ff @(posedge clk) begin y <= a + b; end
 assert property (@(posedge clk) ((~{31'd0, a != b}) >> s) >= x) else $display("no");
endmodule
