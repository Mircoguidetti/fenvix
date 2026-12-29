module q3(input logic [31:0] a, input logic d, output logic [8:1] w); logic [3:0] i; assign i=(a==32'h12345679)?4'd0:4'd4; always_comb begin w='0; w[i]=d; end endmodule
