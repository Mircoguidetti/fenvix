module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [4095:0] sh; always_ff @(posedge clk) if (en) sh <= {sh[4087:0], d}; assign q = sh[4095 -: 8], r = sh[{a,b,3'b0} +: 8];
endmodule
