//C clk=2@0,clk2=6@1
module case_612000039(input logic clk, clk2, rst_n, en, input logic [7:0] x, z, input logic [3:0] v, input logic [2:0] s, output logic [7:0] y0, output logic [7:0] y1, output logic [7:0] y2);
logic [7:0] m0 [0:7]; assign m0[0] = x;
always_ff @(posedge clk) if (!rst_n) begin m0[3] <= 0; end else if (s[0]) begin m0[s] <= z; end
logic [7:0] h2 [0:3];
always_comb begin h2[0] = x; if (s[1]) h2[0] = z; end
for (genvar i=0;i<3;i++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h2[i+1] <= '0; end else if (s[0]) begin h2[i+1] <= h2[i] ^ h2[i+1]; end
logic [7:0] h5 [0:3];
always_comb begin h5[0] = x; if (s[1]) h5[0] = z; end
always_ff @(negedge clk2 or negedge rst_n) if (!rst_n) begin for (int i=1;i<=3;i++) h5[i] <= 0; end else begin for (int i=0;i<3;i++) if (v[i%4]) h5[i+1] <= (en ? h5[i] : z); end
assign y0 = m0[s];
assign y1 = h2[3];
assign y2 = h5[3] ^ h5[3];
endmodule
