module r14(input clk, input signed [1:0][15:0] w, output logic b, output logic [15:0] f);
 always_ff @(posedge clk) begin f <= w[1]; b <= 32'(w) < 5; end
endmodule
