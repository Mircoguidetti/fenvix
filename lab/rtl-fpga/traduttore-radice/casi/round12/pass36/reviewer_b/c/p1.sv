module p1 #(parameter string MODE="FAST", parameter real F=2.5, localparam int K=$rtoi(F*4))(input clk, input [7:0] d [4], input [1:0] s, output logic [7:0] q [4], output [7:0] y, output logic [15:0] z);
typedef logic [7:0] ar_t [4]; ar_t r; 
always_ff @(posedge clk) begin r <= d; if (s==3) r[1:2] <= d[2:3]; q <= '{0: r[s], 3: 8'hff, default: r[0]}; end
generate if (MODE=="FAST") begin : f assign y = r[2] + K; end else assign y = 0; endgenerate
wire [7:0] h = f2.y2; if (1) begin : f2 wire [7:0] y2 = r[3]; end
always_comb begin z = 0; for (int i=0, j=3; i<4; i++, j--) z = z + r[i]*r[j]; end
endmodule
