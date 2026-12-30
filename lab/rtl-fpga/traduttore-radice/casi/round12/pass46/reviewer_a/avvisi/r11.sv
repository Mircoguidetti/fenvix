module r11(input clk, input signed [1:0][7:0] w, output logic b, output logic [7:0] f);
 always_ff @(posedge clk) begin f <= w[1]; b <= $signed(24'(w)) < $signed(8'd5); end
endmodule
