module t #(parameter real F=12.5)(input clk, output logic [7:0] y, input [7:0] a); localparam int D = int'(F*2.0); localparam W = $rtoi(F); always_ff @(posedge clk) y <= a * D + W; endmodule
