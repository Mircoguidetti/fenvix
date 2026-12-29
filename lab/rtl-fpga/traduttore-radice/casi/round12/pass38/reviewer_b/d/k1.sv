module k1(input clk, input signed [15:0] pos, r, input [7:-4] tap, input signed [2:0] s, output logic o, output logic [2:0] p);
 always_ff @(posedge clk) begin o <= tap[pos - r]; p <= s; end
endmodule
