module t(input logic clk, input logic [63:0] d, input logic [2:0] sh, input logic [3:0] len, input logic rst, output logic [127:0] w, output logic [15:0] keep, output logic [4:0] fill, output logic [7:0] csum);
 logic [127:0] b; logic [4:0] n; wire [15:0] k = (16'd1 << len) - 1; always_ff @(posedge clk) if (rst) begin b <= 0; n <= 0; end else if (n + len > 16) begin b <= 128'(d); n <= len; end else begin b <= b | (128'(d) << (n*8)); n <= n + len; end
 assign w = b >> {sh,3'b0}, keep = k, fill = n; always_comb begin csum = 0; for (int i=0;i<16;i++) if (keep[i]) csum = csum + b[8*i+:8] + (csum[7] ? 1 : 0); end
endmodule
