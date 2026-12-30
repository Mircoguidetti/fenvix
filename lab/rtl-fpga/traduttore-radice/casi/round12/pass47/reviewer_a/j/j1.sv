module t(input clk, input [3:0] n, input signed [3:0] s, input c, e, input [7:0] a, b, output logic [7:0] m [8], output logic [7:0] w, output logic [15:0] v, output logic [2:0] x);
// writes joined by Verilator, with three branches, and by a case
always_ff @(posedge clk) begin
 case ({c, e}) 0: m[n] <= a; 1: m[3'(n)] <= b; 2: m[n[2:0]] <= a + b; default: m[n] <= 0; endcase
 if (c) v[n[3:0]] <= a[0]; else if (e) v[4'(n + 5'd3)] <= b[0]; else v[n + 5'd3] <= 1;
 if (e) w[3'(n)] <= c; else w[n] <= !c;
 x <= c ? x + 1 : x; end
endmodule
