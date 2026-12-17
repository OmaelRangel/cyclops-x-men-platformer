pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
--            xman
--[[          todo:
😐: <1 can be shot    <0 kill u
-9:boss
-8:demon
-3:orb
-2:maus
 0:spawner
 1:collectable
 2:collectable
99:goal

]]
cartdata"beamer"
printh("\n\n-------\n-start-\n-------")
function _init()
	mapw,maph,⧗,level,웃=1024,448,0,1
	log_map()
	restart()
end
function restart()
	ticks=0
	for █ in all(█s) do
	 --printh(█.id)
		█:destroy()
	end
	dset(0,0)
	local s0,xx,yy=dget(0),20,116
	if s0>0 then--saved spawn tile
		xx,yy=s0%128*8,s0\128*8-10
	end
	웃=m웃(xx,yy)
	load_map(level)
	cam=m_cam(웃)

	process_map()
end

function _update60()
	ticks+=1 ⧗+=.03125
	if(웃)웃:update()cam:upd()
	
--	for s in all(█s)do s:upd()end
	for s in all(⌂s)do s:upd()end
	for s in all(😐s)do s:upd()end
	for s in all(●s)do s:upd()end
	for s in all(♥s)do s:upd()end
end

function _draw()
	cls()
	local cx,cy = cam:cam_pos()
	for i=0,21 do
	 for j=0,12 do
	 	spr(14,i*16-cx*.25,j*16-cy*.25,2,2)
	 end
	end

	--if(웃 and 웃.st!="ded")
	camera(cam:cam_pos())
	map(0,0,0,0,mapw/8,maph/8)
--	for s in all(█s)do s:drw()end	
	for s in all(⌂s)do s:drw()end	
	for s in all(😐s)do s:drw()end	
	for s in all(●s)do s:drw()end	
	for s in all(♥s)do s:drw()end	
	if(웃)웃:draw()
	for s in all(░s)do s:drw()end		
	--map(0,0,-cx*.125,-cy*.125,mapw/8,maph/8,0x80)
	--hud
	camera(0,0)
	draw_hud()
	runcors()
end
----------------------------cors
_cors={}
function runcors()
 for c in all(_cors) do
  if costatus(c) != 'dead' then
   coresume(c)
  else
   del(_cors,c)
  end 
 end
end

function wipe()
	add(_cors,cocreate(function()
			--pause=true
		 --for i=1,45 do yield() enれ➡️:d
			_winperc=0 
			fillp""
			while _winperc<1 do
				if(_winperc>.2)fillp(⌂)
				if(_winperc>.4)fillp(♥)
				if(_winperc>.65)fillp(ˇ)
				rectfill(0,0,127,64-64*_winperc,0)
				rectfill(0,64+64*_winperc,127,127,0)
				_winperc+=1/16 yield()
			end
			pause=nil fillp""
		end))				
end
--------------------------------
--sfx
snd=
{
	jump=0,
}
--music tracks
mus=
{

}
--math
--------------------------------
--point to box intersection.
function box(px,py,x,y,w,h)
	if flr(px)>=flr(x) and flr(px)<flr(x+w) and
				flr(py)>=flr(y) and flr(py)<flr(y+h) then
		return true
	else
		return false
	end
end
--box to box intersection
function box_box(x1,y1,w1,h1,
																	x2,y2,w2,h2)
	local xd,xs=x1-x2,w1*0.5+w2*0.5
	if abs(xd)>=xs then return false end
	local yd,ys=y1-y2,h1*0.5+h2*0.5
	if abs(yd)>=ys then return false end
	return true
end
--square root.
function sqr(a) return a*a end
--round to the nearest whole number.
function round(a) return flr(a+0.5) end
--utils
--------------------------------
function spro(sp,x,y,w,h,f,pals,t,o)
	local w,h=w or 1,h or 1
	for i=0,15do pal(i,o or 0)end
	if(t)palt(0,false)palt(t,true)
	for j=-1,1do for i=-1,1 do
		spr(sp,x+i,y+j,w,h,f)
	end end pal()
	if(pals and pals!="")pal(split(pals))
	if(t)palt(0,false)palt(t,true)
	spr(sp,x,y,w,h,f)
	pal()
end
--print string with outline.
function printo(str,startx,
															 starty,col,col_bg)
	for j=-1,1do for i=-1,1do
	print(str,startx+i,starty+j,col_bg or 0)
	end end
	print(str,startx,starty,col)
end
--print string centered with outline.
function printc(str,y,col,col_bg)
	local len=#str*3--+(special_chars*3
	local startx,starty=64-len/2,y-2
	printo(str,startx,starty,col,col_bg)
end
----------------------camera----
--make the camera.
function m_cam(target)
	local c=
	{
		tar=target,--target to follow.
		pos=m_vec(target.x,target.y),
		--how far from center of screen target must
		--be before camera starts following.
		--allows for movement in center without camera
		--constantly moving.
		pull_threshold=16,
		x_treshold=4,y_treshold=16,
		--min and max positions of camera.
		--the edges of the level.
		pos_min=m_vec(64,64),
		pos_max=m_vec(mapw-64,maph-64),--64
		shake_remaining=0,
		shake_force=0,
		upd=function(self)
			self.shake_remaining=max(0,self.shake_remaining-1)
			--follow target outside of
			--pull range.
			if self:pull_max_x()<self.tar.x then
				self.pos.x+=min(self.tar.x-self:pull_max_x(),self.x_treshold)
			end
			if self:pull_min_x()>self.tar.x then
				self.pos.x+=min(self.tar.x-self:pull_min_x(),self.x_treshold)
			end
			if self:pull_max_y()<self.tar.y then
				self.pos.y+=min(self.tar.y-self:pull_max_y(),self.y_treshold)
			end
			if self:pull_min_y()>self.tar.y then
				self.pos.y+=min(self.tar.y-self:pull_min_y(),self.y_treshold)
			end
			--lock to edge
			if(self.pos.x<self.pos_min.x)self.pos.x=self.pos_min.x
			if(self.pos.x>self.pos_max.x)self.pos.x=self.pos_max.x
			if(self.pos.y<self.pos_min.y)self.pos.y=self.pos_min.y
			if(self.pos.y>self.pos_max.y)self.pos.y=self.pos_max.y
		end,
		cam_pos=function(self)
			--calculate camera shake.
			local shk=m_vec(0,0)
			if self.shake_remaining>0 then
				shk.x=rnd(self.shake_force)-(self.shake_force/2)
				shk.y=rnd(self.shake_force)-(self.shake_force/2)
			end
			return round(self.pos.x-64+shk.x),
			       round(self.pos.y-64+shk.y)
		end,
		pull_max_x=function(self)
			return self.pos.x+self.pull_threshold
		end,
		pull_min_x=function(self)
			return self.pos.x-self.pull_threshold
		end,
		pull_max_y=function(self)
			return self.pos.y+self.pull_threshold
		end,
		pull_min_y=function(self)
			return self.pos.y-self.pull_threshold
		end,
		shake=function(self,ticks,force)
			self.shake_remaining=ticks
			self.shake_force=force
		end
	}
	return c
end

--░          fxs
-----------------------------fxs
░s={}
function m░(x,y,dx,dy,life,c)
 s={x=x,y=y,dx=dx,dy=dy,
    life=life or 20,c=c or {},ci=0,
    drw=function(s)
     u_░(s)
     s.y+=(2-s.life*.5)--grav
					pset(s.x,s.y,s.cnow)
    end,
    destroy=x_░
   }
 add(░s,s) return s
end
function x_░(s)
 del(░s,s)
end
function u_░(s)
	s.cnow,s.cnow2=s.c[ceil(s.ci)%#s.c+1],
	               s.c[ceil(s.ci+2)%#s.c+1]
	if(rnd()>.8)s.ci+=1	--s.ci+=.25
	if(s.life<0)s:destroy()return
	s.x+=s.dx
	s.y+=s.dy
	s.life-=1
end
function m_points(x,y,txt,life)
 local s=m░(x,y,0,-.3,
        life or 45,
        (#txt>3)and {14} or {8})
 s.txt,s.drw=txt.."",function(s)
 	u_░(s) 
 	printo(s.txt,s.x,s.y,
 	 (ticks%15>7) and s.cnow or 6,
 	 1)
 end
end
function m_boom(x,y,c)
 sfx(35)--life de 5.75
 s=m░(x,y,0,0,15.75,c or split"8,14")
 s.t=0
 s.drw=function(s)
  u_░(s)  s.t+=.5
  local t,explodex,explodey=flr(s.t),s.x,s.y
	 pal(8,s.c[1])
	 pal(14,s.c[2])
	 spr(112+t,explodex,explodey)
	 spr(112+t,explodex+8,explodey,1,1,true)
	 spr(112+t,explodex,explodey+8,1,1,false,true)
	 spr(112+t,explodex+8,explodey+8,1,1,true,true)
	 pal()
 end
end
function m_puff(x,y,c)
 sfx(36)
 s=m░(x,y,0,-.75,7.5,c or split"9,10")
 s.t=0
 s.drw=function(s)
  u_░(s)  s.t+=.5
	 pal(9,s.c[1])
	 pal(10,s.c[2])
	 spr(116+s.t,s.x,s.y+2,1,1,rnd()>.5)
	 pal()
 end
end
function m_hearts(x,y)
 for i=0,1,.0625 do
		local s=m░(x,y,cos(i)*2.5,sin(i)*2.5,40,split"8,14")
		s.drw=function(s)
			u_░(s)
			print("♥",s.x,s.y,s.cnow,2)
		end
	end
end
function m_desintegrate(x,y)
 for i=0,1,.125 do
--4240
  local co,si=cos(i)*3,sin(i)*3
		local s=m░(x+co,y+si,co*2,si*2,30)
		s.drw=function(s)
			u_░(s)
			circfill(s.x,s.y,s.life%3+1.5,s.life%3==1 and 14 or 8)
		end
	end
end
-------------------------------
--█    abstract base obj
█s={}
function m█(x,y,typ,ico)
	srand(#█s)
	local r,id=-1,1
	while r==-1 do
		r=rnd(32767)\1--slo but safe
		for █ in all(█s)do
		 if r==█.id then break
		 else id=r end
		end
	end
	s={id=id,x=x,y=y,typ=typ,ico=ico or "??",
				dx=0,dy=0,
				w=8,h=8,sp=0,
				--outl,
				st="idl",tst=rnd(3)\1,
	█upd=function(s)
		s.tst+=.03125
	end,
	█drw=function(s)
			--[[--
			rectfill(s.x-s.w/2,
												s.y-s.h/2,
												s.x+s.w/2,
												s.y+s.h/2,10)
			?s.st,s.x,s.y-18,7												
			--]]
	end,
	█destroy=function(s)
		del(█s,s)
	end,
	chst=function(s,nst)
		if s.st!=nst then
		 s.st,s.tst=nst,0 
		 --printh(s.ico.."="..s.id.." new st<-"..nst)
		 return true
		end
	end
	}--s={}
	add(█s,s)return s
end

-->8
--웃 advanced micro platformer
--[[
jump=2 levels
long jump=3 levels
double jump=5 levels
triple jump=8 levels
quadruple jump=10 levels
]]
function m웃(x,y)
 local s=m█(x,y,0,"P1")
 s.max_dx,s.max_dy,
 s.jump_speed,s.acc,s.dcc,
 s.air_dcc,s.grav,
 s.jump_num,s.max_jumps,
 s.jump_hold_time,
 s.min_jump_press,s.max_jump_press,
 s.jump_btn_released,
 s.grounded,s.airtime,
 s.♥,s.max♥,
 s.w--,s.iframes
  =1.125,2.5,--max_dx,max_dy,
   -1.4,.05,.7,--jump_speed,acc,dcc,
   1,.15,--air_dcc,grav
   0,4,--jump_num,max_jumps,
   0,--jump_hold_time,
   5,15,--min_jump_press,max_jump_press
   true,--jump_btn_released
   false,0,--grounded,airtime
			2,3,
			5
	
	s.update=function(self)
	 local x,y,st,tst=self.x,self.y,
	 																	self.st,self.tst
	 
		s:█upd()
		if st=="ded"then
			if tst==.03125 then
			 m_boom(x-8,y-8,{12,9})
			 m_desintegrate(x,y)
			elseif tst>1 then
			 --self:destroy()
			 wipe()
			 restart()
			end
		 return
		elseif st=="spw"then
		 --if(self.grounded)set_anim"spw"printh"ani spw"
		 return
		elseif st=="end"then
			--printh(st..":"..tst)
			if x!=self.x1 then
				s.x=x+(self.x1-x)/6
 			if(abs(x-self.x1)<1)s.x=self.x1
			end
			if y!=self.y1 then
				s.y=y+(self.y1-y)/4
				if(abs(y-self.y1)<1)s.y=self.y1
			end
		 if tst>3 then
		 	level+=1
		 	printh("new level: "..level)
		 	wipe()
		 	restart()
		 end
		 return --stop updating!!!
		elseif st=="hit"then
		
		else--!hit !ded !spw !end
			if s.iframes then--invincible
				s.iframes-=1
				if(s.iframes<0)s.iframes=nil
			end		
		 for e in all(😐s) do 
			 if box_box(self.x,self.y,
															self.w,self.h,
															e.x,e.y,e.w,e.h)
				then
		 	 if self.dy>0 and e.typ>0
		 	 then--cayendole
		 	  if e:chst("ded") then
		 	  	self.jump_num=0
		 	   self.dy-=30--s.jump_speed*30--jump
		 	  end
		 	  sfx(33)--smush enemy
		 	  cam:shake(5,2)
		 	 elseif not self.iframes 
		 	    and (e.typ>0 or
		 	         e.st=="atk"  )
		 	 then--vulnerable to 😐
			 	  if self:chst"hit"
			 	  then--new st only
			 	   self:set_anim"hit"
			 	   --printh"player hit!"
			 	   cam:shake(9,6)
			 	   if self.♥>1 then
			 	   	self.♥-=1
				 	   self.iframes=75--invincibility
				 	   --take damage
				 	  	sfx(37)
				 	  else	
				 	  	sfx(38)
				 	  	self:chst"ded"
				 	  	return 	--die and reset
				 	  end
			 	  end--chst"hit"
					end
				end
			end--4all😐s
 		for ♥ in all(♥s) do 
			 if box_box(self.x,self.y,
															self.w,self.h,
															♥.x,♥.y,♥.w,♥.h)
				then
					♥:destroy()
				end
			end		
		end--if not hit
			--track button presses
		local bl,br --⬅️left,➡️right
		if(self.st!="hit")bl,br=btn(⬅️),btn(➡️)

			--move left/right
		if bl==true then
			self.dx-=self.acc
			br=false--handle double press
		elseif br==true then
			self.dx+=self.acc
		else
			if self.grounded then
				self.dx*=self.dcc
			else
				self.dx*=self.air_dcc
			end
		end
		--limit walk speed
		self.dx=mid(-self.max_dx,self.dx,self.max_dx)
		--move in x
		self.x+=self.dx
		--hit walls
		collide_side(self)
		--jump buttons
		self.jump_button:update()	
		--jump is complex.
		--we allow jump if:
		--	on ground
		--	recently on ground
		--	pressed btn right before landing
		--also, jump velocity is
		--not instant. it applies over
		--multiple frames.
		if self.jump_button.is_down then
			--is player on ground recently.
			--allow for jump right after 
			--walking off ledge.
			local on_ground=(self.grounded or self.airtime<5)
			--was btn presses recently?
			--allow for pressing right before
			--hitting ground.
			local new_jump_btn=self.jump_button.ticks_down<10
			--is player continuing a jump
			--or starting a new one?
			--if (new_jump_btn and not on_ground)then
			--end
			if self.jump_hold_time>0 
				  or ((on_ground 
				  				or self.jump_num<self.max_jumps-1)
				  and new_jump_btn) 
			then
					if self.jump_hold_time==0--first frame
					then
						if not on_ground
						 and self.dy!=0--collideroof 						
						then
							m●(self.x,self.y,0,4)
							cam:shake(5,3)
							self:set_anim"jmp"
							s:chst"air"
							self.jump_num+=1
						end			
						sfx(32)--new jump snd
					 for i=1,4 do
       m░(self.x,self.y+11,
      					(self.dx*.5+rnd(.7))*(self.flp and 1 or -1),
      					-1,
      					10,split"5,0,6")
					 end
					end
					self.jump_hold_time+=1
					--keep applying jump velocity
					--until max jump time.
					if self.jump_hold_time<self.max_jump_press then
						self.dy=self.jump_speed--keep going up while held
					end
			 end
			else
				self.jump_hold_time=0
			end
			
			--move in y
			self.dy+=self.grav
			self.dy=mid(-self.max_dy,self.dy,self.max_dy)
			self.y+=self.dy
			self.x=mid(0,self.x,1024)
			self.y=mid(-4,self.y,452)
			if(self.y>451)self:chst"ded"
			--cuidado:collide floor esta dos veces
			if not self.grounded 
			   and collide_floor(self)
			then 
				m_puff(self.x-3,self.y+2)
			end
			--floor
			if not collide_floor(self)then
				if self.curanim=="ray" 
					and self.animtick>=0
					and self.curframe<3--#self.anims[self.curanim]
				then
				 --
				elseif self.st!="hit"then
					if self.jump_num>0 then
						self:set_anim"jm2"
					else
						self:set_anim"jmp"
						s:chst"air"
					end
				end
				self.grounded=false
				self.airtime+=1
			end--floor
			--roof
			collide_roof(self)
			if btnp(🅾️)and self.st!="hit"
			then
			 local dyy=0
			 if(btn(⬆️))dyy=-2--1.75
			 if btn(⬇️) and
		    self.jump_num<
		         self.max_jumps-1 
		  then
		   dyy=1.5 self.dy-=3
		   self.jump_num+=1
			 end
 	 	m●(self.x,
 	 	    self.y+rnd(2)-1,
 	 					self.flp and -3or 3,
 	 					dyy)
 			self:set_anim"ray"
 			s:chst"ray"
 			cam:shake(5,3)
 			self.dx=self.flp and.75or-.75
			else
			 if self.st=="hit" and self.tst<.03125 then
 			 self.dy=-2
 			 self.dx=self.flp and 1or -1
			 elseif self.grounded then
					if br then
						if self.dx<0 then
							--pressing right but still moving left.
							self:set_anim"sld"
						else
							self:set_anim"wlk"
							s:chst"wlk"
						end
					elseif bl then
						if self.dx>0 then
							--pressing left but still moving right.
							self:set_anim"sld"
						else
							self:set_anim"wlk"
							s:chst"wlk"
						end
					else
						if self.curanim=="ray"
								and self.animtick>=0
								and self.curframe<3
						then
						else--if self.st!="hit"then
							self:set_anim"idl"
							s:chst"idl"
						end
					end
				--else--not grounded
				end--mio	
			end--btn🅾️
			--flip
			if br then
				self.flp=nil
			elseif bl then
				self.flp=true
			end
			--anim tick
			self.animtick-=1
			if self.animtick<=0 then
				self.curframe+=1
				local a=self.anims[self.curanim]
				self.animtick=a.ticks--reset timer
				if self.curframe>#a.frames then
					self.curframe=1--loop
				end
			end
	end---------------end update
	
	
	
	
	
	
	--draw the player
	s.draw,s.destroy=function(s)
			local a=s.anims[s.curanim]
			local frame,outl=a.frames[s.curframe],0
			local st,tst,x,y,flp,pals=s.st,s.tst,s.x,s.y,s.flp
			if(st=="ded")return
			if st=="spw" then
			 outl=12
			 if tst==.125 then
			 		add(_cors,cocreate(function()
			 			local msg="level "..level
			 			for i=0,100 do
			 				if(i>50)msg="ready"
			 				if(i%26<15)printc(msg,64,9,0)
			 				yield()
			 			end
			 		end))
			 end
			 if tst<2 then
			  printo(":\n|",x-1,y-(2-tst)*196,7,12)
			  return
			 end
			 if tst<2.2 then
			  frame=37
			 elseif tst<2.4 then
			  frame=38
			 else
			 	s:chst"idl"
			 end
			elseif st=="end" then
				if(y==s.y1)frame,s.flp=27,tst*2.5%2<1
				if tst>1 then
					pals="1,2,3,400,5,6,7,8,4,10,11,1,5,14,15"
				end
				if tst>1.5 then
				 return
				end
			end
			if(s.iframes and tst*3%1>.6)outl=8
			s:█drw()
			spro(frame,
				x-(s.w/2),
				y-(s.h/2),
				1,1,--s.w/8,s.h/8,
				flp,
				pals,nil,
				outl)
--			?s.st,s.x,s.y-9,7
	end,--draw
	function (s)--destroy
	 printh"destroyed player"
		--pause=60
		--wipe()	 
		s:█destroy()
  --웃=nil
	 --restart()
	end
	--todo: generalize button index.
	s.jump_button={
	 웃=s,
		update=function(self)
				--start with assumption
				--that not a new press.
				self.is_pressed=false
				if btn(❎) and 웃.st!="hit"
				then
					if not self.is_down then
						self.is_pressed=true
					end
					self.is_down=true
					self.ticks_down+=1
				else
					self.is_down=false
					self.is_pressed=false
					self.ticks_down=0
				end
			end,
			--state
			is_pressed=false,--pressed this frame
			is_down=false,--currently down
			ticks_down=0,--how long down
		}--jump_button
		s.anims=
		{
			["idl"]=
			{
				ticks=7,--how long is each frame shown.
				frames=split"20,20,20,20,20,20,21,20,20,21,20,20,20,20,20,20",--what frames are shown.
			},
			["wlk"]=
			{
				ticks=5,
				frames={16,17,18,19},
			},
			["jmp"]=
			{
				ticks=1,
				frames={26}
			},
			["jm2"]=--double jump/shoot
			{
				ticks=10,
				frames=split"35,36,36,36,36,36,36,36,36,36,36,36,36,36,36,36,36"
			},			
			["sld"]=
			{
				ticks=7,
				frames={22},
			},
			["ray"]=
			{
				ticks=8,
				frames={23,24,25},
			},
			["hit"]=
			{
				ticks=8,
				frames={21},
			},
			["spw"]=
			{
				ticks=6,
				frames={37,38,38,38},
			}
		}		
  s.curanim,s.curframe,
  s.animtick,s.flp="idl",1,0,nil

--request new animation to play.
	s.set_anim=function(self,anim)
		if(anim==self.curanim)return--early out.
		local a=self.anims[anim]
		self.animtick=a.ticks--ticks count down.
		self.curanim=anim
		self.curframe=1
		offset=self.flp and -10 or 4
		if(anim=="sld")m_puff(self.x+offset,self.y)
	end--set_anim


	s:chst"spw"
	
	return s
end

--******************************
--make 2d vector
function m_vec(x,y)
	local v=
	{
		x=x,
		y=y,
		get_length=function(self)--get the length of the vector
			return sqrt(self.x^2+self.y^2)
		end,
		get_norm=function(self)  --get the normal of the vector
			local l = self:get_length()
			return m_vec(self.x/l,self.y/l),l;
		end,
	}
	return v
end


--check if pushing into side tile and resolve.
--requires self.dx,self.x,self.y, and 
--assumes tile flag 0 == solid
--assumes sprite size of 8x8
--returns which tile it's colliding
function collide_side(self,nostop)
	local offset,spri,
	      xx,yy=self.w/3
	for i=self.w/-3,self.w/3,2 do
	 --if self.dx>0 then      ----➡️
		xx,yy=(self.x+offset)/8,
								(self.y+i)/8
	 spri=mget(xx,yy)
		if fget(spri,0) then
			if(not nostop)self.dx=0
			self.x=(self.x+offset)\8*8-offset
			return yy\1*128+xx\1
		end
	 --elseif self.dx<0 then  ----⬅️
		xx,yy=(self.x-offset)/8,(self.y+i)/8
		spri=mget(xx,yy)
		if fget(spri,0) then
			if(not nostop)self.dx=0
			self.x=(self.x-offset)\8*8+8+offset
			return yy\1*128+xx\1
		end
--	end
	end
	return nil--didn't hit a solid tile.
end
--check if pushing into floor tile and resolve.
--requires self.dx,self.x,self.y,self.grounded,self.airtime and 
--assumes tile flag 0 or 1 == solid
function collide_floor(self)
	--only check for ground when falling.
	if(self.dy<0)return nil
	local landed
	--check for collision at multiple points along the bottom
	--of the sprite: left, center, and right.
	for i=self.w/-3,self.w/3,2 do
		local xx,yy=(self.x+i)/8,(self.y+self.h/2)/8
		local sprite=mget(xx,yy)
		if fget(sprite,0) 
		 or(fget(sprite,1)and self.dy>=0)
		then
			self.dy,self.y,self.grounded,
			self.airtime,
			self.jump_num,landed
			=0,
			 ((self.y+self.h/2)\8*8)-self.h/2,
				true,
				0,0,--for the double jump of the player
				yy\1*128+xx\1--true and the tile number
		end
	end
	return landed
end
--check if pushing into roof tile and resolve.
--requires self.dy,self.x,self.y, and 
--assumes tile flag 0 == solid
function collide_roof(self)
	--check for collision at multiple points along the top
	--of the sprite: left, center, and right.
	for i=-(self.w/3),(self.w/3),2 do
 	local xx,yy,sprite=
               (self.x+i)/8,
               (self.y-self.h/2)/8
 	sprite=mget(xx,yy)
		if fget(sprite,0)then
			self.dy,self.y,
			self.jump_hold_time
			  =0,--for the 웃
						(self.y-self.h/2)\8*8+8+self.h/2,
						0
			return yy\1*128+xx\1
		elseif fget(sprite,1)--for ●
		 or fget(sprite,1) then
			return yy\1*128+xx\1
		end
	end
end




-->8
--😐        enemies
--[[
slow patrol(toads spr 45)
spike(spiked)
slow patrol sploder
floating orb sin
grounded left/right
juicer
surprise jumper
shooter(shooted)
--]]
😐s={}
function m😐(x,y,typ)
	local dx,dy,w,h,sp,grav,st,tst
								=0,0,8,8,54,2
	if(typ==1)dx,st=-0.25,"wlk"
	if(typ==-1)sp=96--trap
	if(typ==-2)sp=103--spring
	if(typ==-3)sp,w,h,tst=64,16,16,0--saw
	local s=m█(x,y,typ,"😐")
	if(st)s:chst(st)
	if(tst)s.tst=tst 
	s.w,s.h,s.dx,s.dy,s.sp,s.grav=
         	    w,h,dx,dy,sp,grav

--	if(typ<0)s.tst=0
	s.upd,s.drw,s.destroy=function(s)
		s:█upd()
		local tst,st,x,y,typ=s.tst,s.st,
																							s.x,s.y,
																							s.typ
	 if st=="ded"then
	  if tst==.03125then
	  	cam:shake(5,3)
	   m_boom(x-8,y-8)--,split"9,10"
	  elseif tst<.5 then
		  m░(x,y,
 							rnd(2)-1,rnd(),
 							13,split"7,8,9,10")
	   s.outl=⧗*4%2>1 and 8 or 0
	  else
	  	s:destroy()	 	
	 	end
	 elseif st=="wlk"then
			if collide_side(s,true) then
			 s.dx*=-1
			end
			s.x+=s.dx
			if not collide_floor(s) then
				s.y+=s.grav
			end
		elseif st=="idl"then
			if(tst==1.75)s:chst"tel"
		elseif st=="tel"then
			if(tst==2.25)s:chst"atk"m_puff(x-4,y+2)
		elseif st=="atk"then
			if typ==-3 then
			 if(tst==3.625)s:chst"rew"
			else
			 if(tst==1.625)s:chst"rew"
			end
		elseif st=="rew"then
			if(tst==.375)s:chst"idl"
	 end
	end,function(s)
		local sp,x,y,w,h,st,tst,typ,ani
  	=s.sp,s.x,s.y,s.w,s.h,s.st,s.tst,s.typ,0
  local tst8=tst*8
		if      typ==1 then
			ani=tst*4%3
		elseif  typ==-1 then
   if(st=="tel")ani=max(tst8%7-3,0)
   if(st=="atk")sp=100
   if(st=="rew")sp,ani=100,tst8%3
  elseif typ==-2 then
  	if(st=="tel")ani=max(tst8%9-3,0)
		elseif typ==-3 then
   if(st=="tel")ani=tst*2%2
   if(st=="atk")sp,ani=68,tst8%4
   if(st=="rew")ani=tst8%2
   ani\=1
		end
		s:█drw()
		spr(sp+ani*w\8,x-w/2,y-h/2,
		     w\8,h\8,s.dx>0,
		     nil,nil,
		     s.outl and s.outl or 0)
		--?s.st,s.x,s.y+18,7
		--?s.id,s.x,s.y+28,7
	end,function(s)
			del(😐s,s)
	end

	add(😐s,s)return s
end
-->8
--●&♥   ray & pickup
♥s={}
function m♥(x,y,typ)
 local s=m█(x,y,1,"♥")
 s.w,s.h=5,5
 s.upd,s.drw,s.destroy=function(s)
  s:█upd()
 end,function(s)--drw
  s:█drw()
 	spr(121+s.tst*4%4,s.x-3,s.y-3)
 end,function(s)---------destroy
 	sfx(40)
 	for i=0,9 do
 		m░(s.x+4,s.y+4,cos(rnd()),sin(rnd()),9,split"8,14,7")
 	end
 	del(♥s,s)s:█destroy() 	
	end
	add(♥s,s)
end
●s={} 
function m●(x,y,dx,dy)
 sfx(34)
 local s=m█(x,y,1,"●")
	s.dx,s.dy,s.w,s.h=dx,dy,8,4
	s.upd,s.drw,s.destroy=function(s)
		s:█upd()
		local tst,st,x,y=s.tst,s.st,s.x,s.y
		s.x+=s.dx s.y+=s.dy
		--s.y+=s.dx*.5 para q baje
	 for 😐 in all(😐s) do 
--	 	if (😐.typ<0)return--traps
	  if box_box(x,y,
														s.w,s.h,
														😐.x,😐.y,
														😐.w,😐.h)
			then
				if(😐.typ>0)😐:chst"ded"
				if 😐.tst==.03125
				then
					s:chst"ded"
				 sfx(55)
				end
			end
	 end--😐
	 --check collisions with map
	 local colf,cols,colr,
	        dust,xx,yy
	        =collide_floor(s),
 	 							collide_side(s),
 	 							collide_roof(s)
	 if colr then
	 	xx,yy=colr%128,colr\128
	 	if fget(mget(xx,yy))==5 then
	 		mset(xx,yy,0)dust=true
	 	end
   s:chst"ded"	
	 elseif cols then
	 	xx,yy=cols%128,cols\128
	 	if fget(mget(xx,yy))==5 then
   	mset(xx,yy,0)dust=true
	 	end
	 	 s:chst"ded"
	 elseif colf then
	 	xx,yy=colf%128,colf\128
	 	if fget(mget(xx,yy))==5 then
	 		mset(xx,yy,0)dust=true
	 	end
   s:chst"ded"
	 end
		if tst>15 or s.st=="ded"then
			if dust then
				for i=0,29 do
			  m░(x,y,
	 							rnd(2)-1,rnd(),
	 							13,split"6,5,2,0")
 			end
			end
   m_boom(s.x-8,s.y-8)
		 s:destroy()
		end
	end,function(s)-------------drw
		if((s.tst*2)%1>.5)pal(8,14)
		local sp=s.dx!=0 and 52or 53
		s:█drw()
		spr(sp,
						s.x-s.w/2,s.y-s.h/2-2,
						1,1,
						s.dx==0 and rnd()>.5 or s.dx<0,
						s.dx!=0 and rnd()>.5 or nil)
		pal()
		--?s.dy,s.x,s.y-8,10
	end,function(s)
		s:█destroy()del(●s,s)
	end
 add(●s,s)--return s
end
-->8
--⌂				   	props
⌂s={}
_sav⌂=nil--sav point
function m⌂(x,y,typ)
 local s=m█(x,y,typ,"⌂")
 if typ==1then
  s.sp,s.w,s.h,s.paloff=28,16,24,
  "1,2,3,4,2,13,6,13,9,10,11,12,5,14,5"
 elseif typ==2then
 	s.sp,s.w,s.h,s.paloff=77,24,36,
 	"1,2,3,4,5,6,6,2,4,10,11,12,13,14,15"
 end
 s.upd,s.drw,s.destroy=function(s)-----upd
 	s:█upd()
 	local x,y,typ,st,tst=
						 	s.x,s.y,s.typ,s.st,s.tst
 	if(not 웃)return
		if box_box(x,y,s.w,s.h,
						웃.x,웃.y,웃.w,웃.h)
		then
			if st!="on"then
				if typ==1 then			
					dset(0,x\8%128+y\8*128)
					_sav⌂=s.id
					if ticks>1 then
					 m_points(x-19,y-4,"save point")
					end
					for ⌂ in all(⌂s)do
					 ⌂:chst"idl"
					end
			
					웃.♥=웃.max♥
				elseif typ==2 then
					웃:chst"end"
					웃.x1,웃.y1=x,y+9
				end
				s:chst"on"	sfx(39)--chime
				if(ticks>1)m_hearts(x-4,y)					

			end--off
		--[[
			if st!="on"then
			 if s.typ=="1"then
					dset(0,x\8%128+y\8*128)
					_sav⌂=s.id
					if ticks>1then--not 1st frame

					end
					 m_hearts(x-4,y)
					 m_points(x-19,y-4,"save point")
					
					for ⌂ in all(⌂s)do
					 if(⌂.typ=="1")⌂:chst"idl"printh"⌂ off"
					end
					s:chst"on"
					
				elseif typ=="2" then
									
				end--typ
	
			end--off
			--]]
		end
	end,function(s)------------drw
		local typ,w,h,st=s.typ,s.w,s.h,s.st
		--if(s.id==_sav⌂)pal(split(s.pal))
		local pals
		if(st!="on")pals=s.paloff
		s:█drw()
		spro(s.sp,s.x-w/2,s.y-h/2+1,w\8,h\8,false,pals,14)
		if typ==2 and st=="on" 
					and s.tst==.25--and s.tst%1>.35
		then
			 		add(_cors,cocreate(function()
			 			for i=0,90 do
			 				if(i%26<15)printc("level cleared!",64,9,0)
			 				yield()
			 			end
			 		end))
		
--		 printo("level cleared",s.x-24,s.y,9,0)
	 end
		--?s.typ,s.x,s.y-22,7
		pal()
 end,function(s)----------destroy
  	del(⌂s,s)
 end
	add(⌂s,s)return s
end
-->8
--         draws
function draw_hud()
 if 웃 then
	 for i=1,웃.max♥ do
	  printo("♥",-7+i*8,2,
	         웃.♥>=i and 14 or 0,2)
	 end
 end
end
-->8
--∧         map
function process_map()
	for i=0,7040 do
		local x,y=i%128,i\128
		local x8,y8=x*8,y*8
		local █,😐=mget(x,y)
		if(█==16)웃=m웃(x8+3,y8+5,1)mset(x,y,0)cam=m_cam(웃)
		if(█==54)m😐(x8,y8,1)mset(x,y,0)
		if(█==28)m⌂(x8+8,y8+11,1)mset(x,y,1)mset(x+1,y,1)
		if(█==96)m😐(x8+4,y8+5,-1)mset(x,y,0)
		if(█==100)😐=m😐(x8+4,y8+5,-1)😐:chst"atk"mset(x,y,0)
		--exit
		if(█==77)m⌂(x8+13,y8+17,2)mset(x,y,0)
		--disc
		if(█==64)m😐(x8+8,y8+8,-3)mset(x,y,0)--😐.dx=3
		if(█==66)😐=m😐(x8+8,y8+8,-3)mset(x,y,0)😐:chst"atk"
		if(█==121)m♥(x8+3,y8+4,1)mset(x,y,0)
	end
end
function load_map(level)
 local table,w=split(maps[level][2]),
 														maps[level][1]
 local h=#table\w
 for i=0,7167 do --clear all
		mset(i%128,i\128,1)
	end
	for i=0,w*h-1 do
		mset(i%w,i\w,table[i+1])
 end
 mapw,maph=w*8,h*8--for cam
end
function log_map()
	local str,w,h,x,y="",32,20
	for i=0,(w*h-1) do
		x,y=i%w,i\w
		--str..="("..x..","..y..")="..mget(x,y)..","
		str..=mget(x,y)..","
		if((i+1)%1800==0)printh(str)str=""
 end
	printh("\n\n----+-----map-----\n\n\n"..str)
end
maps={
{32,"62,62,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,47,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,11,0,11,0,11,0,0,0,11,0,0,0,0,0,63,47,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,11,0,11,0,11,0,54,0,11,0,0,54,0,0,63,46,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,11,0,11,0,58,58,58,58,58,58,58,58,0,0,63,62,0,0,0,0,0,0,0,0,0,0,54,0,0,0,0,0,11,54,11,54,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,39,40,40,40,41,0,0,0,0,58,58,58,58,58,0,0,0,0,0,0,0,0,0,0,63,62,0,16,0,0,0,0,0,59,0,59,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,46,46,0,0,0,0,0,59,0,46,0,54,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,62,47,46,46,46,0,0,59,46,62,46,46,46,46,46,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,62,0,47,62,62,46,46,46,62,62,47,47,47,62,62,0,0,0,0,0,0,0,56,0,0,0,0,0,0,0,63,62,47,0,0,47,47,62,47,47,62,62,0,0,11,62,62,0,0,0,0,0,46,46,46,0,0,0,0,0,0,46,63,62,77,0,0,0,0,47,0,0,47,47,0,0,11,62,62,46,46,46,46,46,62,47,47,46,0,0,0,46,46,62,63,62,0,0,0,0,0,0,0,0,0,11,0,0,11,47,47,47,47,47,47,47,47,46,46,47,0,0,0,47,47,47,63,63,0,0,0,0,0,0,0,0,0,11,0,54,11,0,0,0,0,0,0,0,0,47,47,0,0,0,0,0,0,0,63,62,0,0,0,0,56,0,0,0,58,58,58,58,58,58,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,46,46,46,46,46,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,62,62,62,62,62,46,46,46,0,0,0,0,46,0,0,0,0,0,0,0,0,0,0,56,0,0,0,0,0,56,63,62,62,62,62,62,62,62,62,62,46,0,0,0,62,0,0,0,54,0,0,0,0,0,0,46,46,46,46,46,46,46,63,62,62,62,62,47,47,62,62,62,62,46,46,46,62,46,46,46,46,46,46,46,46,46,46,62,62,62,62,62,62,62,63,62,47,47,47,0,0,47,47,47,47,62,63,62,47,47,62,62,62,62,62,62,62,62,62,62,62,62,62,62,62,62,63,"},

{16,"62,62,47,47,47,47,47,47,11,0,11,0,10,0,10,62,62,47,11,0,11,0,11,0,11,0,0,0,77,0,0,62,47,0,11,0,11,0,11,121,11,0,0,0,0,0,0,62,46,0,11,0,11,0,58,58,58,0,0,46,0,0,0,62,62,0,58,58,58,0,0,11,0,66,0,62,0,0,0,62,62,0,0,11,0,64,0,11,0,0,0,62,46,46,46,47,62,0,121,11,0,0,0,11,0,0,0,47,47,47,62,13,62,58,58,58,0,0,0,11,0,0,0,11,0,0,47,46,63,0,0,11,0,0,0,11,0,0,0,11,0,0,11,62,63,0,0,11,0,0,0,11,0,0,0,11,0,0,11,63,63,58,58,58,58,0,0,11,0,121,0,11,0,0,11,62,63,0,0,0,0,0,0,58,58,58,58,58,0,0,11,62,63,0,0,0,0,0,0,0,0,0,0,0,0,58,58,62,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,62,62,0,0,0,0,0,0,0,0,0,46,46,46,0,0,62,62,46,46,46,46,46,46,46,46,46,62,63,62,46,46,62,"},
{24,"62,62,47,47,47,47,47,47,11,0,11,0,0,47,47,47,47,47,47,47,47,47,47,62,62,11,0,11,0,0,0,11,11,54,11,0,0,0,0,0,0,11,0,11,0,11,0,47,47,11,0,11,0,0,58,58,58,58,58,0,0,0,0,0,0,11,0,11,0,11,0,46,46,11,121,11,0,0,0,11,64,0,0,0,0,0,0,0,0,11,0,11,0,58,58,62,62,58,58,58,0,0,0,11,0,0,46,0,0,0,0,0,0,11,0,11,0,0,0,63,62,0,0,11,0,0,0,11,0,0,62,0,0,0,0,0,0,58,58,58,0,0,0,62,62,0,0,11,54,0,46,11,0,0,62,66,0,66,0,0,0,0,11,64,0,66,0,63,62,46,46,46,46,46,62,11,0,0,62,0,0,0,0,46,0,121,11,0,0,0,0,63,62,62,47,47,62,62,47,11,0,0,62,46,0,46,46,62,58,58,58,0,0,0,0,62,62,62,0,11,47,47,0,58,58,58,62,47,0,47,62,62,0,0,0,0,0,0,0,62,62,47,0,11,0,0,0,11,0,0,47,0,0,0,62,62,0,0,0,0,54,46,0,62,62,0,0,11,0,0,0,11,0,0,11,0,0,0,62,47,46,46,46,46,46,62,0,63,62,0,0,58,58,58,58,58,0,0,11,0,0,46,47,0,47,47,47,47,47,47,0,63,63,0,0,0,0,0,0,0,0,0,11,0,54,62,0,0,0,0,0,0,0,0,0,62,62,16,0,0,0,0,0,0,0,58,58,58,58,62,0,77,0,0,0,0,0,0,0,62,62,46,46,46,46,46,0,0,0,0,0,0,0,62,0,0,0,0,0,0,64,0,0,62,62,62,62,62,62,62,46,46,46,0,0,121,0,63,0,0,0,0,0,0,0,0,0,63,62,62,62,62,62,62,62,62,62,46,0,0,0,62,0,0,0,54,0,0,0,0,0,63,62,62,62,62,47,47,62,62,62,62,46,46,46,62,46,46,46,46,46,46,46,46,46,46,62,47,47,47,0,0,47,47,47,47,62,63,62,47,47,62,62,62,62,62,62,62,62,62,"},
{32,"62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,58,0,0,0,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,58,58,58,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,58,58,58,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,58,58,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,58,58,58,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,58,58,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,77,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,28,0,58,58,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,57,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,58,58,0,0,58,58,58,58,58,58,58,58,58,58,58,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,62,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,63,63,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,46,0,0,0,0,0,0,0,0,0,0,0,63,63,46,46,46,46,46,46,46,46,46,46,46,46,46,46,46,46,46,46,47,46,46,46,46,46,46,46,46,46,46,46,63"},

}
__gfx__
0000000055555555000000000000000000028000000000000002800060411161feeeeee87bbbbbb3015d00000005000056666666111111111111101110111111
00000000000000000002800000000000000aa90000028000000aa90060491161e8888882b3333331015d00000050500065511551122222210000100000100000
0000000000000000000aa900000280000008f200000aa9000008f20060499161e8811882b337733101d500000050500065155551127888210010100100101001
00000000000000000008f200008aa900008339000082f2000083300060499961e8866882b336653100d150000005000051155551128998210110110101101101
00000000000000000083b1000822f2000023a90008223a000023ab0060099961e8877282b3355131001d50000005000065511511128998210000000100000001
0000000000000000022bab000023b100020b3000000bb000020b390060019961e8822182b3311331001d00000050500065555151128888211110111111101111
0000000000000000000b0b0000bbabb000090000009390000009000060011961e8888882b33333310105d0000050500065555151122222c10010100000101000
000000000000000000090900009000900090000009000000009000006001116182222222311111110150d0000005000051111115111111110000100100100001
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000c0000000000ed6767766d6dd50e0111101110111101
0000c000000000000000c000000000000000c0000000000000000000000670e00dc0001e0000c000000048800000c000d676777766d6dd500000100100100001
000248000000c000000488000000c000009488000000c00000000c00004ee77e04880e000004880000000f0000088400d676777766d6dd500010100000101000
0000f090000248000000f0000004880000c0f0000094880000004880000700e000cf00010000f000009dc0090000c000d676777766d6dd501110111111101111
000ccdd00000f00000dcc0000000f000000dc00000c0f09000000f0000dc6700000cd0e0000dc0e0000d9cd00000c900d676777766d6dd500000000100000001
090d9d00000dcd00000d9c90000dc090000d9c90000dcc000090cd00006760000909c000000d9c0100dc0900000cdd0011111111111111100110110101101101
00c00dd0000c9c0000dd00c000dc9c00000c0d0000dc9dd0000d9c90000c060000cdc000000d0d0000900000009d0c00d676777766d6dd500010100100101001
000000090000c900090009000000c9000090009000900090009c0d00009d09000090090000090c90000000000090000011111111111111100000100000100000
00000000000000000000000000060000000c0000000000000000000011111111111111111111111111111111111111102f828ff88221282066666666d151151d
00007600000000000000000009eee0000088400000000000000000001dd667777777777777766dd14888eeee884844502f828ff88221282077777777d155551d
0000760000007600000c00c006070090000f0000000000000000700010115555555555555555110111111111111111102f828ff88221282066666666d111111d
0000600000007600000dccd0006666000900cd9000000000000777001dd667777777777777766dd148e8eeee884844502f828ff882212820dddddddddd1111dd
00067600000060000001cc000006700000dc9d00000070000000700010115555555555555555110148e8eeee884844502f828ff882212820dd1111dddddddddd
000ddd000006760000c11d0000700c00000900d000777770070777071dd667777777777777766dd148e8eeee884844502f828ff882212820d111111ddddddddd
00070700007ddd700c22d1000c600900000cd090070777070077777010115555555555555555110108e8eeee884844502f828ff882212820d155551d55555555
00060600006000600c00d0000900000000009000077777770070007011111111111111111111111104484884444445002f828ff882212820d151151d11111111
000000000000000000000000000000000000080000008000000000000000000077000000d600566d7777777701d6d5101111111111111110d155551dd1666d1d
000090000000000000009000000000000080888000008800000000000000000060770000d605606d6666666601d6d510d666777766d6dd50d111151dd16dd51d
0000f000000090000000f000000000000808888800888080000000007777770000607700d656006d6500005601d6d5101111111111111110d155551dd16dd51d
0770f7007770f0700770f700000c00c08888888800088800000777006060626000006860d660006d0650056001d6d510d676777766d6dd50d151111dd16dd51d
7777c7707770f7707777c770000dccd00088888800888880777668600707066000000660d665006d0065560001d6d510d676777766d6dd50d155551dd16dd51d
707ccc700077c700700cc0700001cc00008088800088888867d7d6600666660007076600d606506d5556655501d6d510d676777766d6dd50d111151dd16dd51d
000c0c0000ccccc0000cc0000cc1d1d00000000000888880066666000001500006660500d600656d6666666601d6d510d676777766d6dd50d155551dd1d5551d
000000000000000000c0c000c02200100000000000088800001005000001500010000050d600066d1111111101d6d510edd6d66dddddd50ed151111dd111111d
000000006d000000000000000dd00000000000000000000000000055555000000000000000000000000000555550000000000000177777777777777777777771
000d0006d500000000006000d6500000000000555550000000000566666d5000000000555550000000000d6666d500000000000055dd1dddddddddddddd1dd55
0006d0ddd50556d0000660dd66005660000055666665500000005666ddd665000000056666650000000566dddd6650000000000057ddd222d2dd2d2d222ddd75
000665dd66dd6600000d65d66dddd600000566ddddd66500000566ddddddd6500005666dddd6650000566ddddddd600000000000511dd8dddd88dd8dd8ddd115
000d6dd555666d000d0dddd555dd6600005666ddddd6660000056dd5555ddd500056d66ddddd66500056665555d665000000000056ddd88ddd88dd8dd8dddd65
0005ddd6dd56d5000605dd6ddd566500000666655566d6050006ddd5dd5ddd6505d6dd6555ddd6d5056dd65dd566665000000000511d1999d9dd9d9dd9d1d115
060dd56dd665ddd00d6dd5dddd656d00056dd66ddd55dd650056dd5d1dd5d665056dd55ddd55dd65056dd5dddd5dd6500000000056dddddddddddddddddddd65
066dd55d1661dd6d00ddd5dd1665ddd0056dd5dd1dd5dd650056d65d51d66665056dd5dd5dd5dd65056dd5dd1d5dd650000000006d11111111111111111111d6
056dd51d6dd5d556005dd15d66d1d56d056dd51dddd5dd650056665dddd5dd65056dd5d61dd5dd65056dd5d1dd5dd6500000000057d500000000000000005d75
0055dd11d11dd5050005dd11d11dd556056dd551d155dd6500566dd1ddd1dd65056dd15ddd66dd65056dd66dd51dd65000000000511100000000000000001115
0000ddd515dd500005d5ddd155dd50050516ddd5556dd6d500056ddd515dd65005d6d661556166150056616155dd65000000000056d500000000000000005d65
005d5dddddd5550000155dddddd5500000566ddddd66d65000051dddd6ddd650005666ddddd66650005666ddddd6150000000000511100000000000000001115
0005551dd55155000001555dd5555000000516dddd66150000005dddd66d1500000516ddddd61500000516dddd6650000000000057d500000000000000005d75
000011015500150000000005550150000000551661655000000005d166165000000055166165500000005d6161d5000000000000511100000000000000001115
0000000150000100000000555000100000000055555000000000005555550000000000555550000000000555555000000000000056d500000000000000005d65
000000110000000000000110000000000000000000000000000000000000000000000000000000000000000000000000000000006d11000000000000000011d6
0000000000000000000000000000000000500050000000000000000000000000022222200000222002220000000000000000000057d500000000000000005d75
000000000000000000000000000000000050005000000000000000000000000028ee88820222e88228e822200000222000000000511100000000000000001115
0000000000000000000000000000000000d000d000500050000000000000000028e888822e88222222228882022288820000000056d500000000000000005d65
000000000000000000000050005000000565056500d000d000500050000000000801858022220d5000002222288e222202222220511100000000000000001115
00000000005000500050006000600050056505650565056500d000d0000000000e0d6de0000d6000000d6d5022226d5028e8888257d500000000000000005d75
00000000006000600060057505d500600565056505650565056505650222222000d550000000555000d550000d65150022222222511100000000000000001115
0d7107d10d7107d10d7107d10d7107d107d607d607d607d607d607d628e888820000155000d5100000001550000ddd55050d6d5056d500000000000000005d65
011111110111111101111111011111110111111101111111011111112222222200566d0000566d0000566d0000566d0000d555506d11000000000000000011d6
000000000000000800008888800e000000000000006660000066000006000000000000000087000000770000007e0000077ee00057d500000000000000005d75
00000000000808ee008888ee08000e800066660006666660066650606650000000600000088870000077000007e8800077e88800511100000000000000001115
000000000000eeee08e8eeee0000800006666660066660600566500005000000000000000828700000770000078280007e22880056d500000000000000005d65
00000008080e8e8e088e8808e000000006666660666666660055066000000000000000000848e000007700000e828000ee228800511100000000000000001115
0000e08e00e8e8e888e887800080000006666650506666656005666500600660000000000888e00000ee00000e888000e888880057d500000000000000005d75
0000088e08ee8e7788e870000e0000000566655006665555006656650000665000000060008e000000ee000000e800000e888000511100000000000000001115
000088e70ee8e7778ee080000800000000555500055555500665055066006500000000500000000000000000000000000000000056d100000000000000001d65
0008ee778eee87778ee80000000000000000000000550000005000006500000006000000000000000000000000000000000000006d15555555555555555551d6
f3e3e3e3e3e3e3e3f3e3e3e3e3e3e3e3e3e3f300f2f2f2f200f2f2f2f2f2f2f300e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2
e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2
f3f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
e3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
e3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3e20000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
f3e3e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2
e2000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00028000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000aa900000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0008f200000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0083b100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
022bab00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000b0b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00090900000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__label__
88888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888
8888822222288ffffff8888888888888888888888888888888888888888888888888888888888888888228228888228822888fff8ff888888822888888228888
8888828888288f8888f8888888888888888888888888888888888888888888888888888888888888882288822888222222888fff8ff888882282888888222888
8888822222288f8888f8888888888888888888888888888888888888888888888888888888888888882288822888282282888fff888888228882888888288888
8888888888888f8888f8888888888888888888888888888888888888888888888888888888888888882288822888222222888888fff888228882888822288888
8888828282888f8888f8888888888888888888888888888888888888888888888888888888888888882288822888822228888ff8fff888882282888222288888
8888882828288ffffff8888888888888888888888888888888888888888888888888888888888888888228228888828828888ff8fff888888822888222888888
88888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110
11001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100
10011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110
11001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100
10011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110
11001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100
10011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110
11001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100
10011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110
11001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100
10011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110
11001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100
10011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110
11001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100
10011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110
11001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100
10011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001
00110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011001100110011
01100110011001100110011001100110011001100110011001100110011066666666666666666666666666666666666666666666666666666666666666666666
11001100110011001100110011001100110011001100110011001100110060000000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060510000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060510000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060510000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060510000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060510000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060510000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060510000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060510000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060517171717171717171717171717171717171717171717100000000000000000000
11001100110011001100110011001100110011001100110011001100110060511000000000000000000000000000000000000000000700000000000000000000
10011001100110011001100110011001100110011001100110011001100160517000000000000000000000000000000000000000000100000000000000000000
00110011001100110011001100110011001100110011001100110011001160511000000000000000000000000000000000000000000700000000000000000000
01100110011001100110011001100110011001100110011001100110011060517666666666666666666666666666666666660000000100000000000000000000
11001100110011001100110011001100110011001100110011001100110060511151515151515151515151515151515151510000000700000000000000000000
10011001100110011001100110011001100110011001100110011001100160517000000000000000000000000000000000000000000100000000000000000000
00110011001100110011001100110011001100110011001100110011001160511000000000000000000000000000000000000000000700000000000000000000
01100110011001100110011001100110011001100110011001100110011060517000000000000000000000000000000000000000000100000000000000000000
11001100110011001100110011001100110011001100110011001100110060511000000000000000000000000000000000000000000700000000000000000000
10011001100110011001100110011001100110011001100110011001100160517000000000000000000000000000000000000000000100000000000000000000
00110011001100110011001100110011001100110011001100110011001160511000000000000000000000000000000000000000000700000000000000000000
01100110011001100110011001100110011001100110011001100110011060517000000000000000000000000000000000000000000100000000000000000000
11001100110011001100110011001100110011001100110011001100110060511000000000000000000000000000000000000000000700000000000000000000
10011001100110011001100110011001100110011001100110011001100160517000000000000000000000000000000000000000000100000000000000000000
00110011001100110011001100110011001100110011001100110011001160511000000000000000000000000000000000000000000700000000000000000000
01100110011001100110011001100110011001100110011001100110011060517000000000000000000000000000000000000000000100000000000000000000
11001100110011001100110011001100110011001100110011001100110060511000000000000000000000000000000000000000000700000000000000000000
10011001100110011001100110011001100110011001100110011001100160517000000000000000000000000000000000000000000100000000000000000000
00110011001100110011001100110011001100110011001100110011001160511000000000000000000000000000000000000000000700000000000000000000
01100110011001100110011001100110011001100110011001100110011060511000000000000000000000000000000000000000000100000000000000000000
11001100110011001100110011001100110011001100110011001100110060517100000000000000000000000000000000000000000700000000000000000000
10011001100110011001100110011001100110011001100110011001100160517710000000000000000000000000000000000000000100000000000000000000
00110011001100110011001100110011001100110011001100110011001160517771171717171717171717171717171717171717171700000000000000000000
01100110011001100110011001100110011001100110011001100110011060517777100000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060517711000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160511171000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060510000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060510000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060510000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060510000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060510000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060510000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060510000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060510000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160510000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160510000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060110000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060550000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160610000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160d10000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060610000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060d10000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160610000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160d10000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060610000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060d10000000000000000000000000000000000000000000000000000000000000000
10011001100110011001100110011001100110011001100110011001100160610000000000000000000000000000000000000000000000000000000000000000
00110011001100110011001100110011001100110011001100110011001160d10000000000000000000000000000000000000000000000000000000000000000
01100110011001100110011001100110011001100110011001100110011060610000000000000000000000000000000000000000000000000000000000000000
11001100110011001100110011001100110011001100110011001100110060d10000000000000000000000000000000000000000000000000000000000000000
55555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555
88888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888
88282888882228222822888888282888882228228822288888888888888888888888888888888888888888888888888888888888888888888888888888888888
88282882882828282882888888282882882828828828288888888888888888888888888888888888888888888888888888888888888888888888888888888888
88828888882828282882888888222888882828828822288888888888888888888888888888888888888888888888888888888888888888888888888888888888
88282882882828282882888888882882882828828888288888888888888888888888888888888888888888888888888888888888888888888888888888888888
88282888882228222822288888222888882228222888288888888888888888888888888888888888888888888888888888888888888888888888888888888888
88888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888888

__gff__
0002000000000001820080800500000000000000000000000000000002020000000000000000000202020202000001010000000000000000000102000000010100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
3e3e2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e000000000000000000000000000000000b000b000b0000000b00000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
2f000000000000000000000000000000000b000b000b0036000b00003600003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
2e000000000000000000000000000000000b000b003a3a3a3a3a3a3a3a00003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e000000000000000000003600000000000b360b36000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e0000000000002728282829000000003a3a3a3a3a000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e001000000000003b003b00000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e2e2e00000000003b002e00360000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e3e2f2e2e2e00003b2e3e2e2e2e2e2e0000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e3e002f3e3e2e2e2e3e3e2f2f2f3e3e0000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e2f00002f2f3e2f2f3e3e00000b3e3e00000000002e2e2e0000000000002e3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e4d000000002f00002f2f00000b3e3e2e2e2e2e2e3e2f2f2e0000002e2e3e3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e0000000000000000000b00000b2f2f2f2f2f2f2f2f2e2e2f0000002f2f2f3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f0000000000000000000b00360b00000000000000002f2f000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e00000000000000003a3a3a3a3a3a000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e2e2e2e2e2e000000000000000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e3e3e3e3e3e2e2e2e000000002e00000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e3e3e3e3e3e3e3e3e2e0000003e000000360000000000002e2e2e2e2e2e2e3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e3e3e3e2f2f3e3e3e3e2e2e2e3e2e2e2e2e2e2e2e2e2e2e3e3e3e3e3e3e3e3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e2f2f2f00002f2f2f2f3e3f3e2f2f3e3e3e3e3e3e3e3e3e3e3e3e3e3e3e3e3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e0000000000000000002f2f2f00003e3e3e3e3e3e3e3e3e2f2f3e3e3e2f2f3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3e00000000000000000000000000003e3e3e2f2f3e3e3e2f00002f2f2f00003f2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e000000000000000000000000000000000000000000000000000000000000000000
3e00000000000000000000000000002f2f2f00002f2f2f00000000000000003f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f2f000000000000000000000000000000000000000000000000000000000000000000
3e0000000000000000000000000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f0000000000000000000000000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f0000000000000000000000000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f0000000000000000000000000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f0000000000000000000000000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f0000000000000000000000000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f0000000000000000000000000000000000000000000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f0000000000000000000000000000000000002e00000000000000000000003f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
3f2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2e2f2e2e2e2e2e2e2e2e2e2e2e3f000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000100001305017040200302e00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
010100001d15018150130500d1500a150071500605003150000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00020000150501f0502e0503f05000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00010000146301e64023640106401a65020650096500b6400c640146400b6300f630056300c6200b6200162000610000000000000000000000000000000000000000000000000000000000000000000000000000
0001000007610086200b6300c62010610106000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000200001f7501d7501b7501975017750157501375021050117501d0500f7500f750200500f750107501475015750000000000000000000000000000000000000000000000000000000000000000000000000000
000500001e1500000017150000000f1500f1500f1500f1500f0400f0300f020000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
010e00001004023040280402b0422904029040290420000028042000002b0402b0322b0222b012000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00030000255502a550000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
