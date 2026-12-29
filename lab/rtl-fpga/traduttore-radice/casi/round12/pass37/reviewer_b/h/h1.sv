// ordering traps: comb depends on state written by many; registers with multiple always; ifdef; generate case; localparam struct; signed part select
module h1(input clk,rst,input signed [7:0] a,b,input [2:0] s,output logic [9:0] o1,output logic signed [15:0] o2,output logic [7:0] o3,output logic o5,output logic [31:0] o6);
 typedef struct packed {logic [7:0] lo; logic [7:0] hi;} cfg; localparam cfg C[2]='{'{8'd3,8'd200},'{lo:8'h80,hi:8'h7f}};
 logic signed [7:0] mm[8]; 
 always_ff @(posedge clk) begin mm[s]<=a; o1<=a[s+:2]+b[7-:4]+{a[6:3]}; o2<=(a[3]?a:b)*(s[0]?-1:1); o3<= $signed(a)>$signed(C[s[0]].lo)&&a<C[s[1]].hi ? C[s[2]].hi:8'($signed(a)>>>s); o5<=(a+b)>8'sd100; o6<={{16{a[7]}},a,b}>>>s; end
endmodule
