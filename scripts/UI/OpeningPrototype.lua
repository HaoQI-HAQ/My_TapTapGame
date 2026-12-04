-- 五分钟叙事原型：单一新人视角，以“看见越界 → 选择回应 → 承担回响”为核心循环。
-- 独立于正式酒局模式，不读写 GameLogic.State，不计入正式存档或结局。
local UI = require("urhox-libs/UI")
local Art = require("UI.ArtTheme")

local OpeningPrototype = {}
local C, A = Art.C, Art.Assets

local function FreshState()
    return {
        scene = "intro",
        decision = 0,
        route = "",
        response = "",
        aftercare = "",
        monday = "",
        history = {},
    }
end

local state = nil

function OpeningPrototype.Reset()
    state = FreshState()
end

local function LogChoice(label)
    state.history[#state.history + 1] = label
end

local function GetScene()
    local s = state
    if s.scene == "intro" then
        return {
            chapter = "序章 · 转正第三周",
            speaker = "旁白",
            text = "你叫林野，刚转正三周。周一你把报表填错，是同级同事梁晴悄悄提醒了你，才没被经理当众点名。\n\n今晚项目组聚餐，你本来只想吃完就回家。",
            choices = {
                { text = "推门进包间，坐到梁晴旁边", next = "arrival" },
            },
        }
    elseif s.scene == "arrival" then
        return {
            chapter = "第一幕 · 饭局刚开始",
            speaker = "梁晴",
            text = "梁晴把包放在靠门的椅子旁：「我九点前得走，明早还要交东西。」\n\n王经理笑着挡在她和门之间：「这么早？我送你回去。」他伸手想搭她肩膀。梁晴侧身躲开：「不用了。」他没有停。桌上其他人突然都忙着看手机。",
            choices = {
                { text = "先问她：「要不要我陪你出去？」", next = "incident", set = { route = "ask" } },
                { text = "当众说：「她已经拒绝了，请你停下。」", next = "incident", set = { route = "boundary" } },
                { text = "一拳打过去，替她出这口气", next = "incident", set = { route = "punch" } },
                { text = "僵住了，低头假装看手机", next = "incident", set = { route = "freeze" } },
            },
        }
    elseif s.scene == "incident" then
        local route = s.route
        if route == "ask" then
            return {
                chapter = "第二幕 · 把选择还给她",
                speaker = "梁晴",
                text = "你没有碰她，也没有替她回答，只压低声音问她需不需要出去。\n\n梁晴看了你一眼：「谢谢你先问我。可以陪我到门口吗？我现在不想一个人待着。」王经理在身后嗤了一声：「年轻人别这么敏感。」",
                choices = {
                    { text = "陪她走到门口，先听她想怎么做", next = "aftercare", set = { response = "listened" } },
                    { text = "立刻替她决定：「我现在就替你找 HR。」", next = "aftercare", set = { response = "overstep" } },
                },
            }
        elseif route == "boundary" then
            return {
                chapter = "第二幕 · 把拒绝说清楚",
                speaker = "王经理",
                text = "你看着王经理：「她已经说不用了，请你停下。」\n\n王经理收回手，脸上的笑淡了：「开个玩笑而已，至于吗？」梁晴仍站在门边，没有替任何人打圆场。",
                choices = {
                    { text = "重复她的拒绝：「她说不用，请你尊重她。」", next = "aftercare", set = { response = "held_boundary" } },
                    { text = "让开门口，问梁晴要不要现在离席", next = "aftercare", set = { response = "opened_exit" } },
                },
            }
        elseif route == "punch" then
            return {
                chapter = "第二幕 · 拳头落下之后",
                speaker = "旁白",
                text = "你一拳打了过去。杯子翻倒，包间瞬间安静。没有人欢呼：梁晴退开一步，王经理捂着脸喊人。\n\n梁晴看着你：「我知道你想帮忙，但你刚才没有问我。现在所有人都在看你的拳头，不是在听我说什么。」",
                choices = {
                    { text = "停下来，承认动手不对，先问她是否安全", next = "aftercare", set = { response = "owned_harm" } },
                    { text = "坚持：「我是在替你出头，你得帮我作证。」", next = "aftercare", set = { response = "demanded_backup" } },
                },
            }
        end
        return {
            chapter = "第二幕 · 没说出口的话",
            speaker = "梁晴",
            text = "你低头看手机。几秒后，梁晴自己从门边离开了。\n\n过了一会儿，她在走廊遇见你：「刚才你也看见了吧？」她没有提高声音，只是在等你回答。",
            choices = {
                { text = "承认自己刚才僵住了，问她现在需要什么", next = "aftercare", set = { response = "apologized_freeze" } },
                { text = "说「我也没办法」，转身回包间", next = "aftercare", set = { response = "withdrew" } },
            },
        }
    elseif s.scene == "aftercare" then
        local responseText = {
            listened = "你陪梁晴走到店外。她缓了一会儿，说：「我想先离开这桌，今晚不想马上做决定。」她没有让你替她处理，只问你能不能听她把刚才的事说完。",
            overstep = "你已经开始替梁晴联系 HR。她打断你：「先等等。要不要投诉应该由我决定，你能先听我说完吗？」",
            held_boundary = "你把那句话重复了一遍。王经理不再伸手，但把你记在了眼里。梁晴低声说：「谢谢你说清楚。接下来怎么做，我想自己决定。」",
            opened_exit = "你把门口让开。梁晴点点头先走出去，你跟在她身后，没有追问。到了安静处，她说：「谢谢。让我缓一下就好。」",
            owned_harm = "你停了下来，承认刚才动手是你的选择。梁晴确认自己没受伤，然后说：「我会处理他越界的事；你也需要为打人负责。两件事不要混成一件。」",
            demanded_backup = "梁晴摇头：「我不会替你证明你做得对。我可以说我看见了什么，但我的事由我自己决定。」经理已经叫了店员过来。",
            apologized_freeze = "你承认自己当时害怕、僵住了，并为没回应道歉。梁晴沉默片刻：「谢谢你没编理由。我现在想先回去。」",
            withdrew = "你转身回到包间。梁晴没有追上来。饭局继续了几分钟，但你再也没听清他们在说什么。",
        }
        return {
            chapter = "第三幕 · 事情不是替她决定",
            speaker = "旁白",
            text = responseText[s.response] or "梁晴需要一点时间。你们都还不知道这件事接下来会怎样。",
            choices = {
                { text = "问她是否愿意让我如实记录亲眼所见", next = "monday", set = { aftercare = "offered_witness" } },
                { text = "先陪她离开喧闹的地方，不追问", next = "monday", set = { aftercare = "gave_space" } },
                { text = "不再追问，回到自己的座位", next = "monday", set = { aftercare = "returned" } },
            },
        }
    elseif s.scene == "monday" then
        local mondayText
        if s.route == "punch" then
            mondayText = "周一早上，经理发来消息：「午休来办公室，我们要谈谈你动手的事。」\n\n几分钟后，梁晴也发来一句：「我会单独说明他越界的部分。你如果作证，请只说你亲眼看到的，也把你打人的事说清楚。」"
        elseif s.route == "freeze" then
            mondayText = "周一早上，梁晴发来消息：「我准备把周五的事记下来。你当时在场，如果你愿意，可以只说你亲眼看见的部分。」\n\n她没有要求你替她做决定，只问你愿不愿意诚实作证。"
        elseif s.route == "boundary" then
            mondayText = "周一早上，经理在群里说：「周五只是误会，别影响团队气氛。」梁晴私信你：「我不想让事情被说成玩笑。你愿意写下当时听到、看到的事实吗？」"
        else
            mondayText = "周一早上，梁晴发来消息：「谢谢你周五陪我出来。我想把事情记下来，但是否正式投诉由我决定。你愿意只就你亲眼看到的部分作证吗？」"
        end
        return {
            chapter = "第四幕 · 周一 09:12",
            speaker = "手机消息",
            text = mondayText,
            choices = {
                { text = "先征求她同意，再一起记录亲眼所见", next = "ending", set = { monday = "with_consent" } },
                { text = "如实写下我看到的，也承认我自己的行为", next = "ending", set = { monday = "own_account" } },
                { text = "不想惹麻烦，先当作没发生", next = "ending", set = { monday = "silence" } },
            },
        }
    end

    -- ending
    local endingTitle, endingText, echo
    if s.monday == "silence" then
        endingTitle = "你选择了沉默"
        if s.route == "punch" then
            endingText = "你没有提交记录。经理仍在追究你动手的事，梁晴则独自处理她遭遇的越界。两件事都没有因为沉默而消失。"
        else
            endingText = "你暂时避开了麻烦。梁晴后来还是按自己的方式处理了这件事，只是没有再来问你愿不愿意作证。你不知道结果如何。"
        end
        echo = "没有人替她决定，也没有人替你承担沉默的后果。"
    elseif s.monday == "with_consent" then
        endingTitle = "你们一起写下事实"
        if s.route == "punch" then
            endingText = "梁晴决定单独提交越界记录，也同意你陪她说明经过。你另写了一份记录，承认自己动手。她说：「谢谢你这次先问我。你的事，也请你自己负责。」"
        elseif s.response == "overstep" or s.response == "demanded_backup" then
            endingText = "梁晴愿意一起记录，但明确划出边界：「我可以说我看到的，不会替你证明你做得对。」你们把她遭遇的事和你自己的选择分开写清楚。"
        else
            endingText = "梁晴决定由自己提交记录，你陪她整理了时间和经过。她说：「我不需要你替我打赢什么，我需要有人愿意把看见的事说清楚。」"
        end
        echo = "她决定如何处理她的事；你决定是否为自己的见证负责。"
    else
        endingTitle = "你如实作证"
        if s.route == "punch" then
            endingText = "你写下自己看见王经理越界，也写明自己打了他。梁晴的陈述由她自己提交。经理要分别面对两件事，你也要为拳头承担后果。"
        elseif s.route == "freeze" then
            endingText = "你写下当时看见的经过，并承认自己一开始僵住了。梁晴没有立刻原谅你，但她收下了你的记录：「至少这次，你没有说没看见。」"
        else
            endingText = "你把自己亲眼看见的动作、听到的话按时间写下来，没有替梁晴描述感受，也没有替她决定是否投诉。她知道你愿意作证。"
        end
        echo = "记录事实，不替别人说话，也不替自己找借口。"
    end
    return {
        chapter = "尾声 · 这不是唯一正确答案",
        speaker = endingTitle,
        text = endingText .. "\n\n" .. echo,
        ending = true,
        choices = {
            { text = "重新体验，换一种回应", restart = true },
            { text = "回到模式选择", exit = true },
        },
    }
end

local function ApplyChoice(choice)
    for key, value in pairs(choice.set or {}) do state[key] = value end
    LogChoice(choice.text)
    state.decision = state.decision + 1
    if choice.restart then
        OpeningPrototype.Reset()
    elseif choice.exit then
        state = nil
    else
        state.scene = choice.next
    end
end

local function CastCard(label, role, imagePath, avatarText, portrait)
    local contents = {}
    if imagePath then
        contents[#contents + 1] = Art.Picture(imagePath, {
            width = "100%", height = portrait and 74 or 94, backgroundFit = "contain",
        })
    else
        contents[#contents + 1] = UI.Panel {
            width = portrait and 54 or 64, height = portrait and 54 or 64,
            alignSelf = "center", justifyContent = "center", alignItems = "center",
            backgroundColor = portrait and {243, 220, 202, 255} or C.lilac,
            borderRadius = portrait and 27 or 32,
            children = {Art.Title(avatarText, portrait and 23 or 28, C.purple, {textAlign = "center"})},
        }
    end
    contents[#contents + 1] = Art.Title(label, 12, C.ink, {width = "100%", textAlign = "center"})
    contents[#contents + 1] = Art.Text(role, 9, C.muted, {width = "100%", textAlign = "center"})
    return Art.Paper(contents, {flexGrow = 1, flexBasis = 0, minWidth = 0,
        padding = portrait and 7 or 10, gap = 4, backgroundColor = C.paper})
end

local function PortraitStage(portrait)
    return UI.Panel {width = "100%", flexDirection = "row", alignItems = "center", gap = portrait and 7 or 12,
        children = {
            CastCard("林野", "刚转正 · 你", A.characters.intern.portrait, "林", portrait),
            CastCard("梁晴", "同级同事", nil, "晴", portrait),
            CastCard("王经理", "直属上级", A.npc.leader.portrait, "王", portrait),
        }}
end

function OpeningPrototype.Create(navigate)
    if not state then OpeningPrototype.Reset() end
    local page = GetScene()
    local locked = false
    local unit = Art.Unit()

    local chapter = Art.Text(page.chapter, 10, C.yellow, {width = "100%", letterSpacing = 1})
    local heading = Art.Title(page.speaker, 22, C.ink, {width = "100%"})
    local bodyText = Art.Text(page.text, 15, C.ink, {width = "100%", lineHeight = 1.85})
    local body = Art.Paper({chapter, heading, bodyText}, {
        width = "100%", maxWidth = 940, alignSelf = "center", padding = 22, gap = 12,
        backgroundColor = C.paper,
    })

    local progressText = Art.Text("五分钟剧情原型 · 选择 " .. math.min(state.decision + 1, 6) .. " / 6",
        10, C.white, {width = "100%"})
    local progress = UI.ProgressBar {
        width = "100%", height = 5,
        value = math.min(1, state.decision / 6),
        fillColor = C.orange, backgroundColor = {58, 54, 51, 255}, borderRadius = 3,
    }
    local progressCard = UI.Panel {width = "100%", paddingHorizontal = 14, paddingVertical = 9,
        gap = 6, backgroundColor = C.dark, children = {progressText, progress}}

    local choiceWidgets = {}
    for index, choice in ipairs(page.choices or {}) do
        local prefix = page.ending and "" or (string.char(64 + index) .. "  ")
        choiceWidgets[#choiceWidgets + 1] = Art.Button(prefix .. choice.text, function()
            if locked then return end
            locked = true
            ApplyChoice(choice)
            if choice.restart then
                navigate("opening_prototype")
            elseif choice.exit then
                navigate("select_mode")
            else
                navigate("opening_prototype")
            end
        end, index % 2 == 0, {
            width = "100%", minHeight = 52, textAlign = "left",
            paddingHorizontal = 16, paddingVertical = 12,
            id = "story_choice_" .. index,
        })
    end
    local choicePanel = Art.Paper(choiceWidgets, {
        width = "100%", maxWidth = 940, alignSelf = "center", padding = 16, gap = 10,
        backgroundColor = C.paper,
    })

    local note = Art.Text(page.ending and "片段结束 · 这不是测验，没有唯一标准答案。" or
        "剧情原型 · 选择会改变她对你的信任，以及你要承担的后果。", 10, C.white,
        {width = "100%", textAlign = "center", lineHeight = 1.5})
    local stack = UI.Panel {width = "100%", maxWidth = 1000, alignSelf = "center", padding = 12 * unit,
        gap = 10 * unit, children = {
            progressCard,
            PortraitStage(false),
            body,
            choicePanel,
            note,
        }}
    local scroll = UI.ScrollView {
        width = "100%", flexGrow = 1, flexBasis = 0, flexShrink = 1, minHeight = 0,
        scrollY = true, showScrollbar = true, children = {stack},
    }
    local safe = Art.Safe({
        Art.Text("五分钟剧情原型 · 饭局目击", 10, C.white,
            {width = "100%", backgroundColor = C.dark, paddingHorizontal = 14, paddingVertical = 7}),
        scroll,
    })
    local root = Art.Root({safe}, A.backgrounds.bbq)

    return Art.Responsive(root, function(w, h, narrow, short)
        local portrait = h > w * 1.05
        local background = Art.Background({id = "bbq"}, portrait) or A.backgrounds.bbq
        root:SetBackgroundImage(background)
        stack:SetStyle({padding = (portrait and 9 or 12) * unit, gap = (short and 7 or 10) * unit})
        body:SetStyle({padding = (portrait and 15 or 22) * unit, gap = 9 * unit})
        bodyText:SetFontSize(Art.FontSize(portrait and 14 or 15))
        heading:SetFontSize(Art.FontSize(portrait and 19 or 22))
        choicePanel:SetStyle({padding = 11 * unit, gap = 8 * unit})
        for _, button in ipairs(choiceWidgets) do
            button:SetStyle({minHeight = math.max(50 * unit, Art.TouchSize(48)), paddingVertical = 10 * unit})
        end
        -- 竖屏把人物牌压紧，保证正文与选项占据主要可读面积。
        local cast = stack.children[2]
        cast:SetStyle({gap = portrait and 5 or 12})
        for _, card in ipairs(cast.children) do
            card:SetStyle({padding = portrait and 6 or 10, gap = 3})
        end
        print(string.format("[StoryPrototype] 排版 %.0fx%.0f，场景=%s", w, h, state.scene))
    end)
end

return OpeningPrototype
