module t(input clk, input [39:0] a, d, input [7:0] x, output logic [319:0] y);
 for (genvar i=0;i<40;i++) begin : g logic [7:0] m [16]; logic [4:0] w, r; wire full = w[3:0]==r[3:0] && w[4]!=r[4]; wire empty = w==r; always_ff @(posedge clk) begin if (a[i] && !full) begin m[w[3:0]] <= x; w <= w+1; end if (d[i] && !empty) r <= r+1; end assign y[8*i+:8] = m[r[3:0]]; end
endmodule
