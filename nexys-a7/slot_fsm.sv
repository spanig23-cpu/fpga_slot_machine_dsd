module slot_fsm(
 input logic clk,reset,spin_pressed,tick,can_spin,
 input logic [31:0] random_value,
 output logic [1:0] reel1,reel2,reel3,reel4,
 output logic spinning,start_round,score_round,result_ready,
 output logic [3:0] reel_stopped);
 typedef enum logic [1:0] {IDLE,SPINNING,EVALUATE,RESULT} state_t;
 state_t state;
 logic [5:0] timer;
 logic [15:0] threshold;
 logic [1:0] final1,final2,final3,final4;
 logic [1:0] symbol,other_symbol;
 logic round_win;
 logic [15:0] category;
 // Transparent virtual-credit demo: 23% base, +4 percentage points
 // after a loss, capped at 44%. Reset after a win.
 // 16-bit thresholds approximate percentages without division.
 localparam logic [15:0] BASE=16'd15073, STEP=16'd2621, CAP=16'd28836;
 assign spinning=state==SPINNING;
 assign result_ready=state==RESULT;
 assign score_round=state==EVALUATE;
 assign start_round=(state==IDLE || state==RESULT)&&spin_pressed&&can_spin;
 assign symbol=random_value[1:0];
 assign other_symbol=symbol+2'd1+{1'b0,random_value[2]};
 assign category=random_value[31:16];
 always_ff @(posedge clk) begin
   if(reset) begin
     state<=IDLE; timer<=0; reel1<=0; reel2<=1; reel3<=2; reel4<=3; reel_stopped<=0;
     threshold<=BASE; round_win<=0; final1<=0;final2<=1;final3<=2;final4<=3;
   end else case(state)
     IDLE,RESULT: if(start_round) begin
       timer<=0; reel_stopped<=0; state<=SPINNING;
       round_win<=random_value[15:0]<threshold;
       if(random_value[15:0]<threshold) begin
         // Conditional on winning: 5/6 small, 2/15 big, 1/30 jackpot.
         if(category<16'd54613) begin
           // Rotate position of the unmatched symbol.
           final1<=symbol;final2<=symbol;final3<=symbol;final4<=symbol;
           case(random_value[4:3])
             0:final1<=other_symbol;
             1:final2<=other_symbol;
             2:final3<=other_symbol;
             3:final4<=other_symbol;
           endcase
         end else if(category<16'd63351) begin
           final1<={1'b0,random_value[5]};final2<={1'b0,random_value[5]};
           final3<={1'b0,random_value[5]};final4<={1'b0,random_value[5]};
         end else begin
           final1<=3;final2<=3;final3<=3;final4<=3;
         end
       end else begin
         // Ensure no three-of-a-kind on a losing round.
         final1<=symbol;final2<=other_symbol;
         final3<=random_value[6:5];final4<=random_value[6:5]+2'd1;
       end
     end
     SPINNING: if(tick) begin
       timer<=timer+1'b1;
       if(timer<19) reel1<=random_value[1:0];
       if(timer<29) reel2<=random_value[9:8];
       if(timer<39) reel3<=random_value[17:16];
       if(timer<49) reel4<=random_value[25:24];
       if(timer==19) begin reel1<=final1;reel_stopped[0]<=1;end
       if(timer==29) begin reel2<=final2;reel_stopped[1]<=1;end
       if(timer==39) begin reel3<=final3;reel_stopped[2]<=1;end
       if(timer==49) begin reel4<=final4;reel_stopped[3]<=1;state<=EVALUATE;end
     end
     EVALUATE: begin
       if(round_win) threshold<=BASE;
       else if(threshold>=CAP-STEP) threshold<=CAP;
       else threshold<=threshold+STEP;
       state<=RESULT;
     end
     default: state<=IDLE;
   endcase
 end
endmodule
