module t(input clk, input [7:0] a, input r, output logic [7:0] y,y1);
always @(posedge clk) if (r) y<=0; else begin : cnt integer i; reg [3:0] n; n=0; for (i=0;i<8;i=i+1) n=n+a[i]; if (n>4) y<=y+n; end
always @(posedge clk or posedge r) if (r) y1<=8'h3; else case ({a[0],y1[0]}) 2'b00: y1<=y1>>1; 2'b01,2'b10: y1<=(y1>>1)^8'hb8; endcase
endmodule
