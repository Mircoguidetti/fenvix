module d2(input logic clk, en, load, input logic [31:0] d, output logic [7:0] n);
 logic [31:0] cnt; wire tc = cnt == 32'd3_000_000;
 always_ff @(posedge clk) if (load) cnt <= d; else if (en) cnt <= cnt + 1;
 always_ff @(posedge tc) n <= n + 1; endmodule
