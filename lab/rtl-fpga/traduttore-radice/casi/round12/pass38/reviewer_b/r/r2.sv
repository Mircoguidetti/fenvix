module r2(input clk, input rst_n, input en, input [31:0] w, input [7:0] d, output logic [7:0] q, output logic [7:0] z, output logic to);
 // watchdog: a registered pulse that resets another block
 logic [31:0] c;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= 0; to <= 0; end else begin c <= en ? 0 : c + 1; to <= c == 32'd50000000; end
 always_ff @(posedge clk or posedge to) if (to) q <= 8'h5a; else q <= q + d;
 always_ff @(posedge clk) if (w == 32'h10203040) z <= q;
endmodule
