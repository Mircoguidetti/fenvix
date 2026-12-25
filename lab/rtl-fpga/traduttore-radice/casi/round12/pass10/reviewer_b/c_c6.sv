module c6(input clk, rst, input [7:0] req, input lock, output logic [7:0] g, output logic [2:0] gi, output logic any, output logic [7:0][3:0] cr, input [2:0] ci, input [3:0] cw, input cwe);
 logic [7:0] mask; logic [7:0] mr; logic [7:0] el; logic held;
 for (genvar i=0;i<8;i++) assign el[i] = req[i] && cr[i]!=0; assign mr = el & mask;
 always_comb begin g='0; priority casez (mr) 8'b???????1: g=8'h01; 8'b??????10: g=8'h02; 8'b?????100: g=8'h04; 8'b????1000: g=8'h08; 8'b???10000: g=8'h10; 8'b??100000: g=8'h20; 8'b?1000000: g=8'h40; 8'b10000000: g=8'h80; default: g = el & (~el+8'd1); endcase end
 always_comb begin gi='0; for (int i=0;i<8;i++) if (g[i]) gi |= 3'(i); any=|g; end
 always_ff @(posedge clk or posedge rst) if (rst) begin mask<='1; for (int i=0;i<8;i++) cr[i]<=4'(i+1); held<=0; end else begin held<=lock&any; if (any && !lock) mask <= ~((g-8'd1)|g); for (int i=0;i<8;i++) case ({g[i], cwe && ci==i}) 2'b10: cr[i]<=cr[i]-1; 2'b01: cr[i]<=cr[i]+cw; 2'b11: cr[i]<=cr[i]+cw-1; default:; endcase end endmodule
