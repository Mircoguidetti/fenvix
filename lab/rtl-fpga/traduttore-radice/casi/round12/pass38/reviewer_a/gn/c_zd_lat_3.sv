//C clk=2
module c_zd_lat_3(input clk, input a,b,c,d, input [1:0] s, input [2:0] t, output logic [0:0] v00, output logic [1:0] v10);
 always @(posedge clk) begin 
  v00 = (((t<5) | d) | ((t>=6) ^ b));
  v00 = ((a ^ a) && (c && (s!=1)));
 end
 always_comb begin v10 = a;
  if ((b || s[1])) begin if (((s!=1) ^ s[0])) begin v10 = 2'd2; end else begin v10 = 2'(v10); end end else begin v10 = 2'(t); case({a,b}) 2'd0: begin v10 = 2'(v10); end 2'd1: begin v10 = {(|t[1:0]),((s!=1) && (s==2))}; v10 = 2'd3; end 2'd2: begin v10[0] = (v10[0] & t[2]); v10 = 2'(v10 + s); end 2'd3: begin v10[0] = ((d ? (t<5) : (s!=1)) | !((s==2))); end endcase end
  v10[1] = ((s[1] && (s!=1)) || (t[2] || c));
 end
endmodule
