module im6(input clk, input [7:0] a, output logic r, output logic [7:0] n);
 logic [7:0] cnt; always_ff @(posedge clk) begin cnt = cnt + a; r <= 15'h0100 == 15'(cnt++); n <= cnt; end
endmodule
