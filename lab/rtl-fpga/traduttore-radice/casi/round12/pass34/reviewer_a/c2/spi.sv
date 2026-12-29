module t(input clk, rst_n, start, miso, cpol, cpha, input [7:0] d, output logic sck, mosi, cs_n, output logic [7:0] q, output logic done);
 logic [4:0] c; logic [7:0] sh; logic run; always_ff @(posedge clk or negedge rst_n) if (~rst_n) begin c <= 0; run <= 0; cs_n <= 1; done <= 0; sh <= 0; q <= 0; end
  else begin done <= 0; if (!run) begin if (start) begin run <= 1; cs_n <= 0; sh <= d; c <= 0; end end else begin c <= c + 5'd1; if (c[0] ^ cpha) sh <= {sh[6:0], miso}; if (c == 5'd17) begin run <= 0; cs_n <= 1; q <= sh; done <= 1; end end end
 assign sck = cpol ^ (run & c[0]), mosi = sh[7];
endmodule
