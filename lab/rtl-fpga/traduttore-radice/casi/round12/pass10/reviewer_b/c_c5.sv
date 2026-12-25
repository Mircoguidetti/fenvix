module c5(input clk, rst, input signed [15:0] xi, output logic signed [15:0] yo, output logic sat, output logic signed [31:0] pow);
 localparam int T=8; localparam logic signed [15:0] H [T] = '{-16'sd120, 16'sd340, -16'sd1200, 16'sd9000, 16'sd9000, -16'sd1200, 16'sd340, -16'sd120};
 logic signed [15:0] z [T]; logic signed [39:0] s; logic signed [31:0] m [T];
 always_ff @(posedge clk) if (rst) begin foreach (z[i]) z[i]<='0; foreach (m[i]) m[i]<='0; end else begin z[0]<=xi; for (int i=1;i<T;i++) z[i]<=z[i-1]; foreach (m[i]) m[i]<=z[i]*H[i]; end
 always_comb begin s=40'sd1<<<13; foreach (m[i]) s+=m[i]; end wire signed [39:0] r = s>>>14;
 always_ff @(posedge clk) begin sat <= r>40'sd32767 || r < -40'sd32768; yo <= r>40'sd32767 ? 16'sh7fff : r < -40'sd32768 ? 16'sh8000 : r[15:0]; pow <= rst ? '0 : pow - (pow>>>4) + ((xi*xi)>>>4); end endmodule
