--CRAAAUUUDEEEEE!!!
--c69069010
local s,id=GetID()
function s.initial_effect(c)
	--Efeito 1 (procedimento de Invocação-Especial, da mão; não usa corrente): "Se um monstro
	--Máquina estiver no campo, você pode Invocar por Invocação-Especial este card da sua mão e
	--ganhar 1000 PV para cada monstro Máquina no campo (você só pode Invocar dessa forma cards
	--com o mesmo nome uma vez por turno)."
	--A trava é explícita no texto: 1 por turno por nome (código compartilhado entre as cópias).
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetValue(SUMMON_TYPE_SPECIAL+1) --marca esta Invocação, para ganhar os PV só depois dela
	c:RegisterEffect(e1)

	--"e ganhar 1000 PV para cada monstro Máquina no campo": ocorre DEPOIS da Invocação
	--(efeito contínuo, sem corrente, só se a Invocação foi feita por este procedimento)
	local e1b=Effect.CreateEffect(c)
	e1b:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1b:SetCondition(s.reccon)
	e1b:SetOperation(s.recop)
	c:RegisterEffect(e1b)

	--Efeito 2 (Efeito Rápido, da mão ou campo): "Quando seu oponente ativar um efeito de
	--monstro da mão e este card estiver na sua mão ou campo (Efeito Rápido): você pode banir
	--este card e pagar 1000 PV; negue o efeito e, logo após, você pode banir de face para baixo
	--1 card aleatório da mão do seu oponente."
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e2:SetCountLimit(1,id+200)
	e2:SetCondition(s.negcon)
	e2:SetCost(s.negcost)
	e2:SetTarget(s.negtg)
	e2:SetOperation(s.negop)
	c:RegisterEffect(e2)

	--Efeito 3 (Efeito Rápido, da mão): "Se o seu oponente ativou um efeito de monstro da mão
	--e este card estiver na sua mão (Efeito Rápido): você pode banir este card e comprar
	--1 card." (sem ";" -> banir este card faz parte do efeito, não é custo)
	--Mesma janela de ativação de "Droll & Lock Bird": um efeito contínuo global levanta um
	--evento próprio depois que o fato ocorre, e o Efeito Rápido (com DELAY) responde a ele.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_CUSTOM+id)
	e3:SetRange(LOCATION_HAND)
	e3:SetCountLimit(1,id+400)
	e3:SetCondition(s.drcon)
	e3:SetTarget(s.drtg)
	e3:SetOperation(s.drop)
	c:RegisterEffect(e3)
	if not s.global_check then
		s.global_check=true
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_CHAINING)
		ge1:SetCondition(s.regcon)
		ge1:SetOperation(s.regop)
		Duel.RegisterEffect(ge1,0)
	end
end

--Monstro Máquina no campo (de qualquer jogador). O texto não diz "de face para cima", mas
--pelas regras só um monstro de face para cima "é" Máquina (virado para baixo não tem tipo).
function s.machfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE)
end

--Efeito 1 (procedimento)
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.machfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
function s.reccon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+1
end
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	local ct=Duel.GetMatchingGroupCount(s.machfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if ct>0 then
		Duel.Recover(tp,ct*1000,REASON_EFFECT)
	end
end

--Oponente ativou um efeito de monstro da mão
function s.handmonfilter(e,tp,ev,re,ep)
	return ep~=tp and re:IsActiveType(TYPE_MONSTER)
		and Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)==LOCATION_HAND
end

--Efeito 2
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return s.handmonfilter(e,tp,ev,re,ep) and Duel.IsChainDisablable(ev)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost() and Duel.CheckLPCost(tp,1000) end
	Duel.PayLPCost(tp,1000)
	Duel.Remove(c,POS_FACEUP,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,1-tp,LOCATION_HAND)
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	Duel.NegateEffect(ev)
	--"e, logo após, você pode": parte opcional, não depende do sucesso da negação
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if #g>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		local sg=g:RandomSelect(tp,1)
		Duel.Remove(sg,POS_FACEDOWN,REASON_EFFECT)
	end
end

--Efeito 3
--global: o oponente de alguém ativou um efeito de monstro da mão -> levanta o evento próprio
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return s.handmonfilter(e,tp,ev,re,ep)
end
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	--ep = jogador que ativou; o efeito rápido só responde se foi o oponente de quem o controla
	Duel.RaiseEvent(eg,EVENT_CUSTOM+id,re,r,rp,ep,ev)
end
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemove() and Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,c,1,0,0)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	--"banir este card e comprar 1 card": as duas partes acontecem
	if c:IsRelateToEffect(e) then
		Duel.Remove(c,POS_FACEUP,REASON_EFFECT)
	end
	Duel.Draw(tp,1,REASON_EFFECT)
end
