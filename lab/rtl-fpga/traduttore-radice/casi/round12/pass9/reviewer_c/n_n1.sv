module n1(input clk, rst_n, input signed [15:0] x, input signed [7:0] cin, input [3:0] ca, input cw, output logic signed [39:0] y, output logic [63:0] acc, output logic signed [15:0] sat);
 logic signed [7:0] c [16]; logic signed [15:0] dl [16]; logic signed [39:0] sum;
 always_ff @(posedge clk) if (cw) c[ca] <= cin;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<16;i++) dl[i] <= 0; else begin dl[0] <= x; for (int i=1;i<16;i++) dl[i] <= dl[i-1]; end
 always_comb begin sum = 0; for (int i=0;i<16;i++) sum += dl[i]*c[i]; end
 always_ff @(posedge clk) begin y <= sum; acc <= acc + {{24{sum[39]}},sum}; end
 assign sat = (y > 40'sd32767) ? 16'sd32767 : (y < -40'sd32768) ? -16'sd32768 : y[15:0];
endmodule
