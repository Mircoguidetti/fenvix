module d9(input logic clk, input logic we, input logic [6:0] wa, input logic [7:0] wd, input logic [6:0] s, output logic [7:0] mx, output logic [7:0] q);
  logic [7:0] r [128]; always_ff @(posedge clk) if (we) r[wa] <= wd; assign q = r[s]; 
  logic [7:0] t [1:255]; for (genvar i=0;i<128;i++) assign t[128+i] = r[i]; for (genvar i=1;i<128;i++) assign t[i] = t[2*i] > t[2*i+1] ? t[2*i] : t[2*i+1]; assign mx = t[1];
endmodule
