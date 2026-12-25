module t(input clk, input [7:0] d, input [1:0] m, output logic [31:0] o, output logic [31:0] z);
 always_ff @(posedge clk) begin logic [7:0] v[1:4]; v='{d,d+8'd1,d+8'd2,d+8'd3};
  case(m) 0: v='{v[4],v[3],v[2],v[1]}; 1: v='{v[2],v[1],v[4],v[3]}; 2: v[2:4]=v[1:3]; 3: v[1:3]=v[2:4]; endcase
  o<={v[1],v[2],v[3],v[4]}; end
 logic [7:0] r[0:3]; always_ff @(posedge clk) begin r[1:3]<=r[0:2]; r[0]<=d; end assign z={r[0],r[1],r[2],r[3]};
endmodule
