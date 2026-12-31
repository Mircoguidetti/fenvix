module t(input clk, input [7:0] a, output logic [7:0] y);
 always_ff @(posedge clk) begin y <= $past(a, 2) ^ {8{$rose(a[0])}} ^ {8{$stable(a)}}; end
endmodule
